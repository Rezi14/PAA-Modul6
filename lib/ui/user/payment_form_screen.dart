import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../models/booking_model.dart';
import '../../providers/payment_provider.dart';
import '../../providers/booking_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/glass_card.dart';

class PaymentFormScreen extends StatefulWidget {
  final BookingModel booking;

  const PaymentFormScreen({super.key, required this.booking});

  @override
  State<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends State<PaymentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _bankNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _accountNameController = TextEditingController();
  final _transactionIdController = TextEditingController();

  String _paymentMethod = 'transfer_bank';

  final List<Map<String, String>> _methods = [
    {'value': 'transfer_bank', 'label': 'Transfer Bank (Simulasi)'},
    {'value': 'e_wallet', 'label': 'E-Wallet (Dana/OVO/GoPay)'},
    {'value': 'kartu_debit', 'label': 'Kartu Debit'},
    {'value': 'kartu_kredit', 'label': 'Kartu Kredit'},
  ];

  @override
  void dispose() {
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _accountNameController.dispose();
    _transactionIdController.dispose();
    super.dispose();
  }

  void _fillDummyReceipt() {
    setState(() {
      _bankNameController.text = 'BCA';
      _accountNumberController.text = '1234567890';
      _accountNameController.text = 'Budi Santoso';
      _transactionIdController.text = 'TX-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Detail transaksi & bukti transfer dummy otomatis berhasil diisi!'),
        backgroundColor: AppColors.success,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _submitPayment() async {
    if (!_formKey.currentState!.validate()) return;

    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    final result = await paymentProvider.createPayment(
      bookingId: widget.booking.id,
      method: _paymentMethod,
      bankName: _bankNameController.text.trim(),
      accountNumber: _accountNumberController.text.trim(),
      accountName: _accountNameController.text.trim(),
      transactionId: _transactionIdController.text.trim().isEmpty ? null : _transactionIdController.text.trim(),
      proofOfPayment: null,
    );

    if (mounted) {
      if (result != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bukti pembayaran berhasil dikirim! Menunggu konfirmasi admin.'), backgroundColor: AppColors.success),
        );
        // Refresh bookings and pop
        Provider.of<BookingProvider>(context, listen: false).fetchBookings();
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(paymentProvider.errorMessage ?? 'Gagal memproses bukti pembayaran.'), backgroundColor: AppColors.error),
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

    final paymentProvider = Provider.of<PaymentProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kirim Pembayaran'),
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
              // Booking Summary
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Rincian Pemesanan', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    const SizedBox(height: 4),
                    Text(
                      widget.booking.car?.name ?? 'Mobil Sewaan',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Kode Sewa: ${widget.booking.bookingCode}',
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                    const Divider(height: 20, color: Color(0x11FFFFFF)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total yang Harus Dibayar', style: TextStyle(fontSize: 13)),
                        Text(
                          rupiahFormat.format(widget.booking.totalPrice),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.accent),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Instructions Card
              const Text('Petunjuk Transfer Pembayaran', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.accent)),
              const SizedBox(height: 12),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Silakan lakukan transfer senilai total harga di atas ke rekening berikut:', style: TextStyle(fontSize: 13)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                          child: const Text('BCA', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent)),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('8901827364', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                              Text('a.n RIDE PRESTIGE INDONESIA', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Payment details inputs
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Form Bukti Pembayaran', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.accent)),
                  TextButton.icon(
                    onPressed: _fillDummyReceipt,
                    icon: const Icon(Icons.bolt_rounded, size: 16, color: AppColors.accent),
                    label: const Text('Bukti Dummy', style: TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Dropdown
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0x15FFFFFF), width: 1),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _paymentMethod,
                    dropdownColor: AppColors.surface,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
                    onChanged: (newValue) {
                      if (newValue != null) {
                        setState(() {
                          _paymentMethod = newValue;
                        });
                      }
                    },
                    items: _methods.map((method) {
                      return DropdownMenuItem<String>(
                        value: method['value'],
                        child: Text(method['label']!),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              CustomTextField(
                controller: _bankNameController,
                labelText: 'Nama Bank Pengirim',
                hintText: 'BCA / Mandiri / BNI / Gopay',
                prefixIcon: Icons.account_balance_rounded,
                validator: (v) => v == null || v.trim().isEmpty ? 'Nama bank wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _accountNumberController,
                labelText: 'Nomor Rekening Pengirim',
                hintText: '0019283748',
                prefixIcon: Icons.pin_outlined,
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.trim().isEmpty ? 'Nomor rekening wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _accountNameController,
                labelText: 'Nama Pemilik Rekening Pengirim',
                hintText: 'John Doe',
                prefixIcon: Icons.person_pin_rounded,
                validator: (v) => v == null || v.trim().isEmpty ? 'Nama pemilik rekening wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _transactionIdController,
                labelText: 'ID Transaksi / Nomor Referensi (Opsional)',
                hintText: 'TRX-901827',
                prefixIcon: Icons.tag_rounded,
              ),
              const SizedBox(height: 32),

              // Action button
              CustomButton(
                text: 'Kirim Bukti Pembayaran',
                isLoading: paymentProvider.isLoading,
                onPressed: _submitPayment,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
