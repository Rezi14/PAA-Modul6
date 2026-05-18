import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../providers/booking_provider.dart';
import '../widgets/booking_card.dart';
import '../widgets/custom_button.dart';
import 'payment_form_screen.dart';

class UserBookingsScreen extends StatefulWidget {
  const UserBookingsScreen({super.key});

  @override
  State<UserBookingsScreen> createState() => _UserBookingsScreenState();
}

class _UserBookingsScreenState extends State<UserBookingsScreen> {
  final List<String> _statuses = ['semua', 'pending', 'confirmed', 'completed', 'cancelled'];
  String _activeStatus = 'semua';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        Provider.of<BookingProvider>(context, listen: false).fetchBookings();
      }
    });
  }

  void _confirmCancellation(String bookingId) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          title: const Text('Batalkan Sewa', style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text('Apakah Anda yakin ingin membatalkan pemesanan sewa mobil ini?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Kembali', style: TextStyle(color: AppColors.textSecondary)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(ctx).pop();
                final provider = Provider.of<BookingProvider>(context, listen: false);
                final success = await provider.cancelBooking(bookingId);
                
                if (mounted) {
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Pemesanan berhasil dibatalkan.'), backgroundColor: AppColors.success),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(provider.errorMessage ?? 'Gagal membatalkan pemesanan.'), backgroundColor: AppColors.error),
                    );
                  }
                }
              },
              child: const Text('Batalkan Sewa', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SEWA SAYA'),
      ),
      body: Consumer<BookingProvider>(
        builder: (context, provider, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Segmented Status horizontal list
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
                            provider.fetchBookings(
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

              // Booking list view
              Expanded(
                child: provider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
                        ),
                      )
                    : provider.errorMessage != null
                        ? Center(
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
                                    text: 'Muat Ulang',
                                    width: 140,
                                    height: 40,
                                    onPressed: () => provider.fetchBookings(
                                      status: _activeStatus == 'semua' ? null : _activeStatus,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : provider.bookings.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.calendar_month_outlined, size: 64, color: AppColors.textMuted),
                                      const SizedBox(height: 12),
                                      const Text(
                                        'Tidak ada riwayat sewa',
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        _activeStatus == 'semua'
                                            ? 'Anda belum pernah memesan sewa mobil premium.'
                                            : 'Tidak ada pemesanan dengan status $_activeStatus.',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: () => provider.fetchBookings(
                                  status: _activeStatus == 'semua' ? null : _activeStatus,
                                ),
                                color: AppColors.accent,
                                child: ListView.builder(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  itemCount: provider.bookings.length,
                                  itemBuilder: (ctx, index) {
                                    final booking = provider.bookings[index];
                                    return BookingCard(
                                      booking: booking,
                                      onTap: () {
                                        // Optional click details
                                      },
                                      onPay: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => PaymentFormScreen(booking: booking),
                                          ),
                                        );
                                      },
                                      onCancel: () => _confirmCancellation(booking.id),
                                    );
                                  },
                                ),
                              ),
              ),
            ],
          );
        },
      ),
    );
  }
}
