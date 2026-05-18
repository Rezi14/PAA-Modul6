import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../providers/booking_provider.dart';
import '../../providers/car_provider.dart';
import '../../providers/payment_provider.dart';
import '../widgets/glass_card.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    await Future.wait([
      Provider.of<CarProvider>(context, listen: false).fetchCars(),
      Provider.of<BookingProvider>(context, listen: false).fetchBookings(),
      Provider.of<PaymentProvider>(context, listen: false).fetchPayments(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final rupiahFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final carProvider = Provider.of<CarProvider>(context);
    final bookingProvider = Provider.of<BookingProvider>(context);
    final paymentProvider = Provider.of<PaymentProvider>(context);

    // Calculations
    double totalRevenue = 0.0;
    for (final p in paymentProvider.payments) {
      if (p.isSuccess) {
        totalRevenue += p.amount;
      }
    }

    final int totalCars = carProvider.cars.length;
    final int availableCars = carProvider.cars
        .where((c) => c.isAvailable)
        .length;
    final int activeRentals = bookingProvider.bookings
        .where((b) => b.isConfirmed)
        .length;
    final int totalTransactions = paymentProvider.payments.length;

    final bool isOverallLoading =
        carProvider.isLoading ||
        bookingProvider.isLoading ||
        paymentProvider.isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('ADMIN DASHBOARD')),
      body: isOverallLoading && totalCars == 0
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
              ),
            )
          : RefreshIndicator(
              onRefresh: _refreshData,
              color: AppColors.accent,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Welcome Title
                    const Text(
                      'Selamat Datang Pengelola,',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Rangkuman Bisnis Hari Ini',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Total Earnings card
                    GlassCard(
                      color: AppColors.accent.withValues(alpha: 0.05),
                      border: Border.all(
                        color: AppColors.accent.withValues(alpha: 0.3),
                        width: 1.5,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total Pendapatan Sukses',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                              Icon(
                                Icons.monetization_on_outlined,
                                color: AppColors.accent,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            rupiahFormat.format(totalRevenue),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppColors.accent,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Dihitung dari $totalTransactions transaksi berhasil terverifikasi',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Grid stats
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.35,
                      children: [
                        _buildGridCard(
                          icon: Icons.directions_car_rounded,
                          color: AppColors.info,
                          title: 'mobil Tersedia',
                          value: '$availableCars / $totalCars',
                        ),
                        _buildGridCard(
                          icon: Icons.key_rounded,
                          color: AppColors.warning,
                          title: 'Sewa Aktif',
                          value: '$activeRentals',
                        ),
                        _buildGridCard(
                          icon: Icons.payment_rounded,
                          color: AppColors.success,
                          title: 'Bukti Pembayaran',
                          value:
                              '${paymentProvider.payments.where((p) => p.isPending).length} Menunggu',
                        ),
                        _buildGridCard(
                          icon: Icons.assignment_rounded,
                          color: AppColors.textSecondary,
                          title: 'Total Order',
                          value: '${bookingProvider.bookings.length}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Recent rentals header
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Pemesanan Terbaru',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.accent,
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Bookings lists
                    bookingProvider.bookings.isEmpty
                        ? const GlassCard(
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Center(
                                child: Text(
                                  'Belum ada pemesanan sewa masuk.',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: bookingProvider.bookings.length > 5
                                ? 5
                                : bookingProvider.bookings.length,
                            itemBuilder: (ctx, index) {
                              final booking = bookingProvider.bookings[index];

                              String getStatusLabel(String status) {
                                switch (status) {
                                  case 'confirmed':
                                    return 'Dikonfirmasi';
                                  case 'completed':
                                    return 'Selesai';
                                  case 'cancelled':
                                    return 'Batal';
                                  default:
                                    return 'Pending';
                                }
                              }

                              Color getStatusColor(String status) {
                                switch (status) {
                                  case 'completed':
                                    return AppColors.success;
                                  case 'cancelled':
                                    return AppColors.error;
                                  case 'confirmed':
                                    return AppColors.info;
                                  default:
                                    return AppColors.warning;
                                }
                              }

                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0x11FFFFFF),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            booking.car?.name ??
                                                'Mobil #${booking.carId.length > 5 ? booking.carId.substring(booking.carId.length - 5) : booking.carId}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Kode: ${booking.bookingCode} • ${booking.duration} hari',
                                            style: const TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: getStatusColor(
                                          booking.status,
                                        ).withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        getStatusLabel(booking.status),
                                        style: TextStyle(
                                          color: getStatusColor(booking.status),
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildGridCard({
    required IconData icon,
    required Color color,
    required String title,
    required String value,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 28),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
