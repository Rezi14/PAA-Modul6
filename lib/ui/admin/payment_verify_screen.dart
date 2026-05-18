import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../models/payment_model.dart';
import '../../providers/booking_provider.dart';
import '../../providers/payment_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/glass_card.dart';

class PaymentVerifyScreen extends StatefulWidget {
  final PaymentModel payment;

  const PaymentVerifyScreen({super.key, required this.payment});

  @override
  State<PaymentVerifyScreen> createState() => _PaymentVerifyScreenState();
}

class _PaymentVerifyScreenState extends State<PaymentVerifyScreen> {
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _verifyPayment(BuildContext context, PaymentProvider paymentProvider) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final bookingProvider = Provider.of<BookingProvider>(context, listen: false);
    final navigator = Navigator.of(context);

    // Show verification confirmation dialog
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Verifikasi Pembayaran', style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
          'Apakah Anda yakin bukti pembayaran ini sudah sesuai dan valid?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              
              final success = await paymentProvider.verifyPayment(
                widget.payment.id,
                status: 'success',
                notes: _notesController.text.trim().isEmpty 
                    ? 'Pembayaran berhasil diverifikasi oleh Admin.' 
                    : _notesController.text.trim(),
              );

              if (success) {
                try {
                  // Automatically confirm the associated booking if not already done by the backend
                  await bookingProvider.confirmBooking(widget.payment.bookingId);
                } catch (e) {
                  debugPrint('Booking already confirmed by backend: $e');
                }
                
                scaffoldMessenger.showSnackBar(
                  const SnackBar(
                    content: Text('Pembayaran berhasil diverifikasi & status pemesanan menjadi "Confirmed"!'),
                    backgroundColor: AppColors.success,
                  ),
                );
                navigator.pop();
              } else {
                scaffoldMessenger.showSnackBar(
                  SnackBar(
                    content: Text(paymentProvider.errorMessage ?? 'Gagal memverifikasi pembayaran.'),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
            child: const Text('Ya, Verifikasi', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _rejectPayment(BuildContext context, PaymentProvider paymentProvider) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final bookingProvider = Provider.of<BookingProvider>(context, listen: false);
    final navigator = Navigator.of(context);

    // Show rejection dialog asking for a reason
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Tolak & Refund Pembayaran', style: TextStyle(color: AppColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Apakah Anda yakin ingin menolak pembayaran ini? Pemesanan yang bersangkutan akan otomatis dibatalkan.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: 'Alasan Penolakan / Catatan',
                labelStyle: const TextStyle(color: AppColors.textSecondary),
                hintText: 'Misal: Bukti pembayaran tidak terbaca/palsu',
                hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0x22FFFFFF)),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: AppColors.accent),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              
              final success = await paymentProvider.refundPayment(
                widget.payment.id,
                refundReason: _notesController.text.trim().isEmpty 
                    ? 'Pembayaran ditolak karena bukti tidak sesuai.' 
                    : _notesController.text.trim(),
              );

              if (success) {
                try {
                  // Automatically cancel the booking if not already done by the backend
                  await bookingProvider.cancelBooking(
                    widget.payment.bookingId,
                    reason: 'Pembayaran ditolak: ${_notesController.text.trim()}',
                  );
                } catch (e) {
                  debugPrint('Booking already cancelled by backend: $e');
                }
                
                scaffoldMessenger.showSnackBar(
                  const SnackBar(
                    content: Text('Pembayaran ditolak & Pemesanan berhasil dibatalkan!'),
                    backgroundColor: AppColors.info,
                  ),
                );
                navigator.pop();
              } else {
                scaffoldMessenger.showSnackBar(
                  SnackBar(
                    content: Text(paymentProvider.errorMessage ?? 'Gagal memproses penolakan.'),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Tolak Pembayaran', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final paymentProvider = Provider.of<PaymentProvider>(context);
    final rupiahFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifikasi Transaksi'),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.background],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Info Card
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.payment.paymentCode,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.accent),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                 'Pemesanan: ${(widget.payment.bookingId.length > 8 ? widget.payment.bookingId.substring(widget.payment.bookingId.length - 8) : widget.payment.bookingId).toUpperCase()}',
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                          _buildStatusBadge(widget.payment.status),
                        ],
                      ),
                      const Divider(height: 32, color: Color(0x15FFFFFF)),
                      _buildDetailRow('Metode Transfer', _getMethodLabel(widget.payment.method)),
                      _buildDetailRow('Nama Pengirim', widget.payment.accountName ?? '-'),
                      _buildDetailRow('Nomor Rekening', widget.payment.accountNumber ?? '-'),
                      _buildDetailRow('Bank Tujuan', widget.payment.bankName ?? '-'),
                      _buildDetailRow('ID Transaksi / Ref', widget.payment.transactionId ?? '-'),
                      const Divider(height: 24, color: Color(0x15FFFFFF)),
                      _buildDetailRow(
                        'Total Transfer',
                        rupiahFormat.format(widget.payment.amount),
                        valueStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.accent),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Actions for Pending Payments
                if (widget.payment.isPending) ...[
                  // Notes input for reject or verify
                  TextField(
                    controller: _notesController,
                    decoration: InputDecoration(
                      labelText: 'Catatan Verifikasi / Alasan Penolakan (Opsional)',
                      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Color(0x22FFFFFF)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: AppColors.accent),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'Tolak',
                          color: Colors.transparent,
                          border: Border.all(color: AppColors.error, width: 1.5),
                          textColor: AppColors.error,
                          isLoading: paymentProvider.isLoading,
                          onPressed: () => _rejectPayment(context, paymentProvider),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomButton(
                          text: 'Verifikasi',
                          color: AppColors.success,
                          isLoading: paymentProvider.isLoading,
                          onPressed: () => _verifyPayment(context, paymentProvider),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  // Shows historical information
                  GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          widget.payment.isSuccess
                              ? Icons.verified_rounded
                              : widget.payment.isRefunded
                                  ? Icons.assignment_return_rounded
                                  : Icons.cancel_rounded,
                          color: widget.payment.isSuccess
                              ? AppColors.success
                              : widget.payment.isRefunded
                                  ? AppColors.info
                                  : AppColors.error,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.payment.isSuccess
                                    ? 'Transaksi Disetujui'
                                    : widget.payment.isRefunded
                                        ? 'Transaksi Di-refund'
                                        : 'Transaksi Ditolak',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.payment.isSuccess
                                    ? 'Pembayaran ini telah diverifikasi dan dana telah diterima.'
                                    : 'Pembayaran ini ditolak atau telah dikembalikan ke pelanggan.',
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {TextStyle? valueStyle}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              style: valueStyle ?? const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String text;

    switch (status) {
      case 'pending':
        color = AppColors.warning;
        text = 'MENUNGGU';
        break;
      case 'success':
        color = AppColors.success;
        text = 'BERHASIL';
        break;
      case 'failed':
        color = AppColors.error;
        text = 'GAGAL';
        break;
      case 'refunded':
        color = AppColors.info;
        text = 'REFUND';
        break;
      default:
        color = Colors.grey;
        text = status.toUpperCase();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 0.5),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  String _getMethodLabel(String method) {
    switch (method) {
      case 'transfer_bank':
        return 'Transfer Bank';
      case 'kartu_kredit':
        return 'Kartu Kredit';
      case 'kartu_debit':
        return 'Kartu Debit';
      case 'e_wallet':
        return 'E-Wallet';
      case 'tunai':
        return 'Tunai';
      default:
        return method;
    }
  }
}
