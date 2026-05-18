import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../providers/booking_provider.dart';
import '../../providers/payment_provider.dart';
import '../../providers/car_provider.dart';
import '../../models/payment_model.dart';
import '../widgets/custom_button.dart';
import '../widgets/glass_card.dart';
import 'payment_verify_screen.dart';

class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  final List<String> _statuses = ['semua', 'pending', 'confirmed', 'completed', 'cancelled'];
  String _activeStatus = 'semua';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        Provider.of<BookingProvider>(context, listen: false).fetchBookings();
        Provider.of<PaymentProvider>(context, listen: false).fetchPayments();
      }
    });
  }

  void _verifyAssociatedPayment(String bookingId) {
    final payments = Provider.of<PaymentProvider>(context, listen: false).payments;
    PaymentModel? payment;
    
    for (final p in payments) {
      if (p.bookingId == bookingId) {
        if (p.isPending) {
          payment = p;
          break;
        }
        payment = p;
      }
    }

    if (payment != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PaymentVerifyScreen(payment: payment!),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada transaksi pembayaran yang perlu diverifikasi untuk pesanan ini.'), backgroundColor: AppColors.warning),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final rupiahFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final dateFormat = DateFormat('dd MMM yyyy', 'id_ID');

    final bookingProvider = Provider.of<BookingProvider>(context);

    // Dynamic Helpers
    Color getStatusColor(String status) {
      switch (status) {
        case 'completed': return AppColors.success;
        case 'cancelled': return AppColors.error;
        case 'confirmed': return AppColors.info;
        default: return AppColors.warning;
      }
    }

    String getStatusLabel(String status) {
      switch (status) {
        case 'confirmed': return 'Dikonfirmasi';
        case 'completed': return 'Selesai';
        case 'cancelled': return 'Batal';
        default: return 'Pending';
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('KELOLA SEWA'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Filter Chips
          Container(
            height: 48,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _statuses.length,
              itemBuilder: (ctx, index) {
                final status = _statuses[index];
                final bool isActive = _activeStatus == status;

                return Padding(
                  padding: const EdgeInsets.only(right: 8.0, top: 4, bottom: 4),
                  child: ChoiceChip(
                    label: Text(
                      status == 'semua' ? 'SEMUA' : status.toUpperCase(),
                    ),
                    selected: isActive,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _activeStatus = status;
                        });
                        bookingProvider.fetchBookings(
                          status: status == 'semua' ? null : status,
                        );
                      }
                    },
                    selectedColor: AppColors.accent,
                    backgroundColor: AppColors.surface,
                    labelStyle: TextStyle(
                      color: isActive ? Colors.black : AppColors.textPrimary,
                      fontSize: 10,
                      fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                      letterSpacing: 0.5,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    side: BorderSide(color: isActive ? AppColors.accent : const Color(0x11FFFFFF), width: 1),
                  ),
                );
              },
            ),
          ),

          // Lists
          Expanded(
            child: bookingProvider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
                    ),
                  )
                : bookingProvider.errorMessage != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.error_outline_rounded, size: 48, color: AppColors.error),
                              const SizedBox(height: 12),
                              Text(
                                bookingProvider.errorMessage!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: AppColors.textSecondary),
                              ),
                              const SizedBox(height: 16),
                              CustomButton(
                                text: 'Muat Ulang',
                                width: 140,
                                onPressed: () => bookingProvider.fetchBookings(
                                  status: _activeStatus == 'semua' ? null : _activeStatus,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : bookingProvider.bookings.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.assignment_outlined, size: 64, color: AppColors.textMuted),
                                const SizedBox(height: 12),
                                const Text(
                                  'Belum ada transaksi sewa',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Tidak ada pemesanan dengan status $_activeStatus.',
                                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: () => bookingProvider.fetchBookings(
                              status: _activeStatus == 'semua' ? null : _activeStatus,
                            ),
                            color: AppColors.accent,
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16.0),
                              itemCount: bookingProvider.bookings.length,
                              itemBuilder: (ctx, index) {
                                final booking = bookingProvider.bookings[index];
                                final bool hasPendingPayment = booking.isUnpaid || booking.paymentStatus == 'unpaid';

                                return GlassCard(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Header
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            booking.bookingCode,
                                            style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent, fontSize: 14),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: getStatusColor(booking.status).withValues(alpha: 0.15),
                                              border: Border.all(color: getStatusColor(booking.status).withValues(alpha: 0.3)),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              getStatusLabel(booking.status),
                                              style: TextStyle(color: getStatusColor(booking.status), fontSize: 10, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Divider(height: 20, color: Color(0x11FFFFFF)),

                                      // Customer Info
                                      Row(
                                        children: [
                                          const Icon(Icons.person_rounded, size: 16, color: AppColors.accent),
                                          const SizedBox(width: 8),
                                          Text(
                                            booking.user?.name ?? 'Pelanggan #${booking.userId.length > 5 ? booking.userId.substring(booking.userId.length - 5) : booking.userId}',
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),

                                      // Car Info
                                      Row(
                                        children: [
                                          const Icon(Icons.directions_car_rounded, size: 16, color: AppColors.textSecondary),
                                          const SizedBox(width: 8),
                                          Text(
                                            booking.car?.name ?? 'Mobil #${booking.carId.length > 5 ? booking.carId.substring(booking.carId.length - 5) : booking.carId}',
                                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),

                                      // Date Range
                                      Row(
                                        children: [
                                          const Icon(Icons.date_range_rounded, size: 16, color: AppColors.textSecondary),
                                          const SizedBox(width: 8),
                                          Text(
                                            '${dateFormat.format(booking.startDate)} - ${dateFormat.format(booking.endDate)} (${booking.duration} Hari)',
                                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                                          ),
                                        ],
                                      ),
                                      const Divider(height: 20, color: Color(0x11FFFFFF)),

                                      // Price
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text('Total Biaya Sewa:', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                                          Text(
                                            rupiahFormat.format(booking.totalPrice),
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.accent),
                                          ),
                                        ],
                                      ),

                                      // Admin Actions
                                      if (booking.isPending || booking.isConfirmed) ...[
                                        const SizedBox(height: 16),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            if (booking.isPending && hasPendingPayment)
                                              ElevatedButton.icon(
                                                onPressed: () => _verifyAssociatedPayment(booking.id),
                                                icon: const Icon(Icons.payment_rounded, size: 16),
                                                label: const Text('Verifikasi Bayar'),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: AppColors.warning,
                                                  foregroundColor: Colors.black,
                                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                ),
                                              ),
                                            if (booking.isPending && !hasPendingPayment)
                                              ElevatedButton.icon(
                                                onPressed: () => _confirmBooking(context, booking.id),
                                                icon: const Icon(Icons.check_rounded, size: 16),
                                                label: const Text('Konfirmasi Sewa'),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: AppColors.info,
                                                  foregroundColor: Colors.black,
                                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                ),
                                              ),
                                            if (booking.isConfirmed)
                                              ElevatedButton.icon(
                                                onPressed: () => _completeBooking(context, booking.id),
                                                icon: const Icon(Icons.done_all_rounded, size: 16),
                                                label: const Text('Selesaikan Sewa'),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: AppColors.success,
                                                  foregroundColor: Colors.black,
                                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                ),
                                              ),
                                            const SizedBox(width: 8),
                                            if (booking.isPending || booking.isConfirmed)
                                              TextButton(
                                                onPressed: () => _cancelBooking(context, booking.id),
                                                style: TextButton.styleFrom(
                                                  foregroundColor: AppColors.error,
                                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                                ),
                                                child: const Text('Batal'),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  void _confirmBooking(BuildContext context, String id) async {
    final provider = Provider.of<BookingProvider>(context, listen: false);
    final success = await provider.confirmBooking(id);
    if (context.mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pemesanan sewa berhasil dikonfirmasi!'), backgroundColor: AppColors.success),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.errorMessage ?? 'Gagal mengonfirmasi sewa.'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  void _completeBooking(BuildContext context, String id) async {
    final provider = Provider.of<BookingProvider>(context, listen: false);
    final success = await provider.completeBooking(id);
    if (context.mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pemesanan sewa berhasil diselesaikan! Mobil siap disewakan kembali.'), backgroundColor: AppColors.success),
        );
        // Refresh cars to update availability
        Provider.of<CarProvider>(context, listen: false).fetchCars();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.errorMessage ?? 'Gagal menyelesaikan sewa.'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  void _cancelBooking(BuildContext context, String id) async {
    final provider = Provider.of<BookingProvider>(context, listen: false);
    final success = await provider.cancelBooking(id);
    if (context.mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pemesanan sewa berhasil dibatalkan oleh Admin.'), backgroundColor: AppColors.success),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.errorMessage ?? 'Gagal membatalkan sewa.'), backgroundColor: AppColors.error),
        );
      }
    }
  }
}

// Add simple GlassCard margin wrapper helper
extension GlassCardMargin on Widget {
  Widget margin(EdgeInsetsGeometry margin) => Container(margin: margin, child: this);
}
