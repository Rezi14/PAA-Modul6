import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../models/car_model.dart';
import '../../providers/booking_provider.dart';
import '../../providers/car_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/glass_card.dart';

class BookingFormScreen extends StatefulWidget {
  final CarModel car;

  const BookingFormScreen({super.key, required this.car});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pickupController = TextEditingController();
  final _returnController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  
  bool _isCheckingAvailability = false;
  bool _isCarAvailable = true;
  int _calculatedDuration = 0;
  double _estimatedPrice = 0.0;

  @override
  void dispose() {
    _pickupController.dispose();
    _returnController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectStartDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
      builder: (context, child) => _buildThemeDatePicker(child),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked;
        if (_endDate != null && _endDate!.isBefore(picked)) {
          _endDate = null;
        }
      });
      _calculateEstimates();
    }
  }

  Future<void> _selectEndDate() async {
    if (_startDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih tanggal mulai terlebih dahulu.'), backgroundColor: AppColors.warning),
      );
      return;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate!.add(const Duration(days: 1)),
      firstDate: _startDate!.add(const Duration(days: 1)),
      lastDate: _startDate!.add(const Duration(days: 90)),
      builder: (context, child) => _buildThemeDatePicker(child),
    );

    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
      _calculateEstimates();
    }
  }

  Widget _buildThemeDatePicker(Widget? child) {
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: const ColorScheme.dark(
          primary: AppColors.accent,
          onPrimary: Colors.black,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
        ),
      ),
      child: child!,
    );
  }

  Future<void> _calculateEstimates() async {
    if (_startDate == null || _endDate == null) return;

    int duration = _endDate!.difference(_startDate!).inDays;
    if (duration <= 0) duration = 1;
    setState(() {
      _calculatedDuration = duration;
      _estimatedPrice = widget.car.pricePerDay * duration;
      _isCheckingAvailability = true;
    });

    // Check with backend availability API
    final carProvider = Provider.of<CarProvider>(context, listen: false);
    final result = await carProvider.checkCarAvailability(
      widget.car.id,
      _startDate!,
      _endDate!,
    );

    setState(() {
      _isCheckingAvailability = false;
      if (result != null) {
        _isCarAvailable = result['isAvailable'] ?? false;
        _estimatedPrice = result['estimatedPrice'] ?? (widget.car.pricePerDay * duration);
      }
    });
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilihlah rentang tanggal sewa Anda.'), backgroundColor: AppColors.warning),
      );
      return;
    }
    if (!_isCarAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mobil ini tidak tersedia pada tanggal tersebut.'), backgroundColor: AppColors.error),
      );
      return;
    }

    final bookingProvider = Provider.of<BookingProvider>(context, listen: false);
    final booking = await bookingProvider.createBooking(
      carId: widget.car.id,
      startDate: _startDate!,
      endDate: _endDate!,
      pickupLocation: _pickupController.text.trim(),
      returnLocation: _returnController.text.trim(),
      notes: _notesController.text.trim(),
    );

    if (mounted) {
      if (booking != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pemesanan berhasil dibuat!'), backgroundColor: AppColors.success),
        );
        // Pop back to rental home lists
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(bookingProvider.errorMessage ?? 'Gagal membuat pesanan.'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final rupiahFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final dateFormat = DateFormat('EEEE, dd MMMM yyyy', 'id_ID');

    final bookingProvider = Provider.of<BookingProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Konfirmasi Sewa'),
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
              // Vehicle Summary Card
              GlassCard(
                child: Row(
                  children: [
                    Container(
                      height: 60,
                      width: 60,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.directions_car_rounded, color: AppColors.accent, size: 32),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.car.brand.toUpperCase(),
                            style: const TextStyle(color: AppColors.accent, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.car.name,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${rupiahFormat.format(widget.car.pricePerDay)} / hari',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Date Selectors
              const Text('Rentang Waktu Sewa', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.accent)),
              const SizedBox(height: 12),
              GlassCard(
                child: Column(
                  children: [
                    _buildDateSelectorRow(
                      icon: Icons.calendar_today_rounded,
                      label: 'Tanggal Mulai',
                      value: _startDate != null ? dateFormat.format(_startDate!) : 'Pilih Tanggal Mulai',
                      onTap: _selectStartDate,
                    ),
                    const Divider(height: 24, color: Color(0x11FFFFFF)),
                    _buildDateSelectorRow(
                      icon: Icons.event_rounded,
                      label: 'Tanggal Selesai',
                      value: _endDate != null ? dateFormat.format(_endDate!) : 'Pilih Tanggal Selesai',
                      onTap: _selectEndDate,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Locations inputs
              const Text('Lokasi & Catatan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.accent)),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _pickupController,
                labelText: 'Lokasi Penjemputan',
                hintText: 'Masukkan alamat penjemputan mobil',
                prefixIcon: Icons.my_location_rounded,
                validator: (v) => v == null || v.isEmpty ? 'Lokasi penjemputan wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _returnController,
                labelText: 'Lokasi Pengembalian',
                hintText: 'Masukkan alamat pengembalian mobil',
                prefixIcon: Icons.location_on_rounded,
                validator: (v) => v == null || v.isEmpty ? 'Lokasi pengembalian wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _notesController,
                labelText: 'Catatan Sewa (Opsional)',
                hintText: 'Tambahkan catatan jika ada permintaan khusus',
                prefixIcon: Icons.notes_rounded,
                maxLines: 2,
              ),
              const SizedBox(height: 24),

              // Billing Details Card
              if (_startDate != null && _endDate != null) ...[
                const Text('Rincian Pembayaran', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.accent)),
                const SizedBox(height: 12),
                GlassCard(
                  child: Column(
                    children: [
                      _buildBillingRow('Durasi Sewa', '$_calculatedDuration hari'),
                      const SizedBox(height: 8),
                      _buildBillingRow('Tarif Harian', rupiahFormat.format(widget.car.pricePerDay)),
                      const Divider(height: 20, color: Color(0x11FFFFFF)),
                      _isCheckingAvailability
                          ? const Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 1.5, valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent)),
                                  ),
                                  SizedBox(width: 8),
                                  Text('Memeriksa ketersediaan mobil...', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                ],
                              ),
                            )
                          : !_isCarAvailable
                              ? const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.error_outline_rounded, color: AppColors.error, size: 18),
                                    SizedBox(width: 8),
                                    Text(
                                      'Mobil terisi/tidak tersedia pada tanggal ini!',
                                      style: TextStyle(color: AppColors.error, fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                )
                              : _buildBillingRow(
                                  'Estimasi Total',
                                  rupiahFormat.format(_estimatedPrice),
                                  valueColor: AppColors.accent,
                                  isTotal: true,
                                ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],

              // Checkout Button
              CustomButton(
                text: 'Konfirmasi Pesanan',
                isLoading: bookingProvider.isLoading,
                onPressed: _startDate != null && _endDate != null && _isCarAvailable && !_isCheckingAvailability
                    ? _submitBooking
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateSelectorRow({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          children: [
            Icon(icon, color: AppColors.accent, size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                  const SizedBox(height: 2),
                  Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const Icon(Icons.arrow_drop_down_rounded, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildBillingRow(String label, String value, {Color? valueColor, bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isTotal ? AppColors.textPrimary : AppColors.textSecondary,
            fontSize: isTotal ? 15 : 13,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppColors.textPrimary,
            fontSize: isTotal ? 18 : 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
