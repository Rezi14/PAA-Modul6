import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../models/booking_model.dart';

class BookingCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onTap;
  final VoidCallback? onPay;
  final VoidCallback? onCancel;

  const BookingCard({
    super.key,
    required this.booking,
    required this.onTap,
    this.onPay,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final rupiahFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final dateFormat = DateFormat('dd MMM yyyy', 'id_ID');

    Color getStatusColor(String status) {
      switch (status) {
        case 'confirmed':
          return AppColors.info;
        case 'completed':
          return AppColors.success;
        case 'cancelled':
          return AppColors.error;
        case 'pending':
        default:
          return AppColors.warning;
      }
    }

    String getStatusText(String status) {
      switch (status) {
        case 'confirmed':
          return 'Dikonfirmasi';
        case 'completed':
          return 'Selesai';
        case 'cancelled':
          return 'Dibatalkan';
        case 'pending':
        default:
          return 'Menunggu';
      }
    }

    Color getPaymentColor(String status) {
      switch (status) {
        case 'paid':
          return AppColors.success;
        case 'refunded':
          return AppColors.warning;
        case 'unpaid':
        default:
          return AppColors.error;
      }
    }

    String getPaymentText(String status) {
      switch (status) {
        case 'paid':
          return 'Lunas';
        case 'refunded':
          return 'Refund';
        case 'unpaid':
        default:
          return 'Belum Bayar';
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    booking.bookingCode,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.accent,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: getPaymentColor(booking.paymentStatus).withValues(alpha: 0.15),
                          border: Border.all(color: getPaymentColor(booking.paymentStatus).withValues(alpha: 0.3)),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          getPaymentText(booking.paymentStatus),
                          style: TextStyle(
                            color: getPaymentColor(booking.paymentStatus),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: getStatusColor(booking.status).withValues(alpha: 0.15),
                          border: Border.all(color: getStatusColor(booking.status).withValues(alpha: 0.3)),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          getStatusText(booking.status),
                          style: TextStyle(
                            color: getStatusColor(booking.status),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(height: 24, color: Color(0x11FFFFFF)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 54,
                    width: 54,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.directions_car_rounded,
                      color: AppColors.accent,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          booking.car?.name ?? 'Mobil #${booking.carId.length > 5 ? booking.carId.substring(booking.carId.length - 5) : booking.carId}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${booking.car?.brand ?? 'Sewa Mobil'} • ${booking.duration} hari',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Total Harga',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        rupiahFormat.format(booking.totalPrice),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  )
                ],
              ),
              const Divider(height: 24, color: Color(0x11FFFFFF)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_month_rounded, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Text(
                        '${dateFormat.format(booking.startDate)} - ${dateFormat.format(booking.endDate)}',
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  if (booking.isPending && booking.isUnpaid) ...[
                    Row(
                      children: [
                        if (onCancel != null)
                          TextButton(
                            onPressed: onCancel,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text('Batal', style: TextStyle(color: AppColors.error, fontSize: 12)),
                          ),
                        const SizedBox(width: 8),
                        if (onPay != null)
                          ElevatedButton(
                            onPressed: onPay,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.accent,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Bayar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
