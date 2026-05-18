import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../models/car_model.dart';
import '../../providers/car_provider.dart';
import '../../services/image_upload_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class CarFormScreen extends StatefulWidget {
  final CarModel? car; // non-null means Edit Mode, null means Create Mode

  const CarFormScreen({super.key, this.car});

  @override
  State<CarFormScreen> createState() => _CarFormScreenState();
}

class _CarFormScreenState extends State<CarFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _brandController;
  late TextEditingController _yearController;
  late TextEditingController _plateController;
  late TextEditingController _colorController;
  late TextEditingController _priceController;
  late TextEditingController _seatsController;
  late TextEditingController _imageController;
  late TextEditingController _featuresController;

  String _type = 'mpv';
  String _transmission = 'manual';
  String _fuel = 'bensin';
  
  bool _isUploadingImage = false;

  final List<String> _types = ['sedan', 'suv', 'mpv', 'hatchback', 'pickup', 'van'];
  final List<String> _transmissions = ['manual', 'automatic'];
  final List<String> _fuels = ['bensin', 'diesel', 'hybrid', 'electric'];

  bool get isEditMode => widget.car != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.car?.name ?? '');
    _brandController = TextEditingController(text: widget.car?.brand ?? '');
    _yearController = TextEditingController(text: widget.car?.year.toString() ?? '2022');
    _plateController = TextEditingController(text: widget.car?.licensePlate ?? '');
    _colorController = TextEditingController(text: widget.car?.color ?? 'Hitam');
    _priceController = TextEditingController(text: widget.car?.pricePerDay.round().toString() ?? '350000');
    _seatsController = TextEditingController(text: widget.car?.seats.toString() ?? '5');
    _imageController = TextEditingController(text: widget.car?.images.isNotEmpty == true ? widget.car!.images.first : '');
    _featuresController = TextEditingController(text: widget.car?.features.join(', ') ?? 'AC, GPS, Bluetooth');
    
    if (isEditMode) {
      _type = widget.car!.type;
      _transmission = widget.car!.transmission;
      _fuel = widget.car!.fuel;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _yearController.dispose();
    _plateController.dispose();
    _colorController.dispose();
    _priceController.dispose();
    _seatsController.dispose();
    _imageController.dispose();
    _featuresController.dispose();
    super.dispose();
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<CarProvider>(context, listen: false);

    // Prepare features list
    final List<String> features = _featuresController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    // Prepare images list
    final List<String> images = _imageController.text.trim().isNotEmpty
        ? [_imageController.text.trim()]
        : [];

    final carData = CarModel(
      id: widget.car?.id ?? '',
      name: _nameController.text.trim(),
      brand: _brandController.text.trim(),
      model: _nameController.text.trim(),
      type: _type,
      year: int.tryParse(_yearController.text) ?? 2022,
      licensePlate: _plateController.text.trim(),
      color: _colorController.text.trim(),
      pricePerDay: double.tryParse(_priceController.text) ?? 350000.0,
      seats: int.tryParse(_seatsController.text) ?? 5,
      transmission: _transmission,
      fuel: _fuel,
      images: images,
      features: features,
      isAvailable: widget.car?.isAvailable ?? true,
    );

    bool success;
    if (isEditMode) {
      success = await provider.updateCar(widget.car!.id, carData);
    } else {
      success = await provider.createCar(carData);
    }

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditMode ? 'Data mobil berhasil diperbarui!' : 'Mobil baru berhasil ditambahkan!'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage ?? 'Terjadi kesalahan sewaktu menyimpan data.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CarProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'EDIT DATA MOBIL' : 'TAMBAH MOBIL BARU'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                controller: _brandController,
                labelText: 'Merek Mobil',
                hintText: 'Toyota / Honda / Mitsubishi',
                prefixIcon: Icons.apartment_rounded,
                validator: (v) => v == null || v.trim().isEmpty ? 'Merek wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _nameController,
                labelText: 'Nama / Model Mobil',
                hintText: 'Avanza / Civic / Pajero Sport',
                prefixIcon: Icons.directions_car_rounded,
                validator: (v) => v == null || v.trim().isEmpty ? 'Nama mobil wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              
              // Type Select
              _buildDropdownField('Tipe Mobil', _type, _types, (val) => setState(() => _type = val!)),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _yearController,
                      labelText: 'Tahun Rilis',
                      hintText: '2022',
                      prefixIcon: Icons.calendar_today_rounded,
                      keyboardType: TextInputType.number,
                      validator: (v) => v == null || v.trim().isEmpty ? 'Wajib' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      controller: _seatsController,
                      labelText: 'Kursi',
                      hintText: '5',
                      prefixIcon: Icons.airline_seat_recline_normal_rounded,
                      keyboardType: TextInputType.number,
                      validator: (v) => v == null || v.trim().isEmpty ? 'Wajib' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _plateController,
                      labelText: 'Plat Nomor',
                      hintText: 'B 1234 CDG',
                      prefixIcon: Icons.badge_outlined,
                      validator: (v) => v == null || v.trim().isEmpty ? 'Wajib' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      controller: _colorController,
                      labelText: 'Warna',
                      hintText: 'Hitam / Putih',
                      prefixIcon: Icons.palette_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              CustomTextField(
                controller: _priceController,
                labelText: 'Harga Sewa / Hari (Rupiah)',
                hintText: '350000',
                prefixIcon: Icons.monetization_on_outlined,
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.trim().isEmpty ? 'Harga sewa wajib diisi' : null,
              ),
              const SizedBox(height: 12),

              // Transmission & Fuel Dropdowns
              Row(
                children: [
                  Expanded(
                    child: _buildDropdownField(
                      'Transmisi', 
                      _transmission, 
                      _transmissions, 
                      (val) => setState(() => _transmission = val!)
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDropdownField(
                      'Bahan Bakar', 
                      _fuel, 
                      _fuels, 
                      (val) => setState(() => _fuel = val!)
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _imageController,
                      labelText: 'Tautan URL Gambar Mobil',
                      hintText: 'https://alamat-gambar.com/mobil.jpg',
                      prefixIcon: Icons.image_outlined,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    height: 58,
                    child: ElevatedButton.icon(
                       onPressed: _isUploadingImage
                          ? null
                          : () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final url = await ImageUploadService.pickAndUploadImage(
                                onLoadingStateChanged: (loading) {
                                  if (mounted) {
                                    setState(() {
                                      _isUploadingImage = loading;
                                    });
                                  }
                                },
                                onError: (errorMsg) {
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text(errorMsg),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                },
                              );
                              if (!mounted) return;
                              if (url != null) {
                                setState(() {
                                  _imageController.text = url;
                                });
                                messenger.showSnackBar(
                                  const SnackBar(
                                    content: Text('Foto berhasil diunggah!'),
                                    backgroundColor: AppColors.success,
                                  ),
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.black,
                        disabledBackgroundColor: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: _isUploadingImage
                                ? const Color(0x11FFFFFF)
                                : AppColors.accent,
                            width: 1,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      icon: _isUploadingImage
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Icon(Icons.add_photo_alternate_rounded, size: 20),
                      label: Text(
                        _isUploadingImage ? 'Unggah...' : 'Pilih Foto',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _featuresController,
                labelText: 'Fasilitas & Fitur (pisahkan dengan koma)',
                hintText: 'AC, GPS, Airbag, Audio, Charger',
                prefixIcon: Icons.list_rounded,
                maxLines: 2,
              ),
              const SizedBox(height: 28),

              CustomButton(
                text: isEditMode ? 'Simpan Perubahan' : 'Tambah Mobil',
                isLoading: provider.isLoading,
                onPressed: _saveForm,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x15FFFFFF), width: 1),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButtonFormField<String>(
          initialValue: value,
          dropdownColor: AppColors.surface,
          decoration: InputDecoration(
            labelText: label,
            labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
            border: InputBorder.none,
          ),
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
          onChanged: onChanged,
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item.toUpperCase()),
            );
          }).toList(),
        ),
      ),
    );
  }
}
