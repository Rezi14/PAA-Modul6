import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../providers/car_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/glass_card.dart';
import 'booking_form_screen.dart';

class CarDetailScreen extends StatefulWidget {
  final String carId;

  const CarDetailScreen({super.key, required this.carId});

  @override
  State<CarDetailScreen> createState() => _CarDetailScreenState();
}

class _CarDetailScreenState extends State<CarDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        Provider.of<CarProvider>(context, listen: false).fetchCarDetail(widget.carId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final rupiahFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Mobil'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Consumer<CarProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
              ),
            );
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 48, color: AppColors.error),
                    const SizedBox(height: 12),
                    Text(
                      provider.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    CustomButton(
                      text: 'Kembali',
                      width: 140,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            );
          }

          final car = provider.selectedCar;
          if (car == null) {
            return const Center(child: Text('Data mobil tidak ditemukan.'));
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Scrollable Details
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Car Image Gallery with premium overlay
                      Stack(
                        children: [
                          if (car.images.isNotEmpty && car.images.first.isNotEmpty)
                            Image.network(
                              car.images.first,
                              height: 240,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (ctx, err, stack) => _buildPlaceholderImage(),
                            )
                          else
                            _buildPlaceholderImage(),
                          
                          // Availability overlay tag
                          Positioned(
                            top: 16,
                            right: 16,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: car.isAvailable ? AppColors.success : AppColors.error,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: AppColors.softShadow,
                              ),
                              child: Text(
                                car.isAvailable ? 'Tersedia Sekarang' : 'Sedang Dipakai',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Brand and Rating
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  car.brand.toUpperCase(),
                                  style: const TextStyle(
                                    color: AppColors.accent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                if (car.rating != null && car.rating! > 0)
                                  Row(
                                    children: [
                                      const Icon(Icons.star_rounded, color: AppColors.accent, size: 22),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${car.rating!.toStringAsFixed(1)} (${car.totalReviews ?? 0} Ulasan)',
                                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            // Car Name
                            Text(
                              car.name,
                              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 0.2),
                            ),
                            const SizedBox(height: 8),
                            // Location info
                            if (car.location != null && car.location!.isNotEmpty)
                              Row(
                                children: [
                                  const Icon(Icons.location_on_rounded, color: AppColors.textSecondary, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    car.location!,
                                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                                  ),
                                ],
                              ),
                            const SizedBox(height: 24),

                            // Specifications Grid
                            const Text(
                              'Spesifikasi Kendaraan',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.accent),
                            ),
                            const SizedBox(height: 12),
                            GridView.count(
                              crossAxisCount: 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 2.8,
                              children: [
                                _buildSpecGridItem(Icons.airline_seat_recline_normal_rounded, 'Kapasitas', '${car.seats} Kursi'),
                                _buildSpecGridItem(Icons.settings_input_component_rounded, 'Transmisi', car.transmission == 'automatic' ? 'Matic' : 'Manual'),
                                _buildSpecGridItem(Icons.local_gas_station_rounded, 'Bahan Bakar', car.fuel.toUpperCase()),
                                _buildSpecGridItem(Icons.calendar_today_rounded, 'Tahun Rilis', '${car.year}'),
                                _buildSpecGridItem(Icons.palette_outlined, 'Warna', car.color ?? 'Krom'),
                                _buildSpecGridItem(Icons.badge_outlined, 'No. Polisi', car.licensePlate),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Features Chips
                            if (car.features.isNotEmpty) ...[
                              const Text(
                                'Fasilitas & Fitur Tambahan',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.accent),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: car.features.map((feature) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: const Color(0x11FFFFFF), width: 1),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.check_circle_outline_rounded, size: 16, color: AppColors.accent),
                                        const SizedBox(width: 6),
                                        Text(
                                          feature,
                                          style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 16),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom Action Panel
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: const Border(top: BorderSide(color: Color(0x15FFFFFF), width: 1)),
                  boxShadow: AppColors.premiumShadow,
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      // Pricing column
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Harga Sewa',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              rupiahFormat.format(car.pricePerDay),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.accent,
                              ),
                            ),
                            const Text(
                              '/ hari',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      
                      // Rent Button
                      Expanded(
                        child: CustomButton(
                          text: car.isAvailable ? 'Sewa Sekarang' : 'Tidak Tersedia',
                          icon: Icons.calendar_month_rounded,
                          onPressed: car.isAvailable
                              ? () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => BookingFormScreen(car: car),
                                    ),
                                  );
                                }
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      height: 240,
      width: double.infinity,
      color: AppColors.surface,
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.directions_car_filled_rounded, size: 64, color: AppColors.textSecondary),
            SizedBox(height: 8),
            Text('Gambar tidak tersedia', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecGridItem(IconData icon, String title, String value) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 24, color: AppColors.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
