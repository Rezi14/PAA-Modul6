import 'package:flutter/material.dart';
import '../models/payment_model.dart';
import '../services/payment_service.dart';

class PaymentProvider extends ChangeNotifier {
  final PaymentService _paymentService = PaymentService();

  List<PaymentModel> _payments = [];
  PaymentModel? _selectedPayment;
  bool _isLoading = false;
  String? _errorMessage;

  List<PaymentModel> get payments => _payments;
  PaymentModel? get selectedPayment => _selectedPayment;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Fetch payments
  Future<void> fetchPayments({String? status}) async {
    _isLoading = true;
    _errorMessage = null;
    Future.microtask(() => notifyListeners());

    try {
      _payments = await _paymentService.getPayments(status: status);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch details of payment
  Future<void> fetchPaymentDetail(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedPayment = await _paymentService.getPaymentDetail(id);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Submit new payment
  Future<PaymentModel?> createPayment({
    required String bookingId,
    required String method,
    required String bankName,
    required String accountNumber,
    required String accountName,
    String? transactionId,
    String? proofOfPayment,
    String? notes,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final payment = await _paymentService.createPayment(
        bookingId: bookingId,
        method: method,
        bankName: bankName,
        accountNumber: accountNumber,
        accountName: accountName,
        transactionId: transactionId,
        proofOfPayment: proofOfPayment,
        notes: notes,
      );
      _payments.insert(0, payment);
      _isLoading = false;
      notifyListeners();
      return payment;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // [ADMIN ONLY] Verify payment
  Future<bool> verifyPayment(String id, {
    required String status, // success or failed
    String? notes,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _paymentService.verifyPayment(id, status: status, notes: notes);
      
      // Update locally
      final index = _payments.indexWhere((x) => x.id == id);
      if (index != -1) {
        final p = _payments[index];
        _payments[index] = PaymentModel(
          id: p.id,
          paymentCode: p.paymentCode,
          bookingId: p.bookingId,
          booking: p.booking,
          userId: p.userId,
          user: p.user,
          amount: p.amount,
          method: p.method,
          status: status,
          proofOfPayment: p.proofOfPayment,
          bankName: p.bankName,
          accountNumber: p.accountNumber,
          accountName: p.accountName,
          transactionId: p.transactionId,
          paidAt: p.paidAt,
        );
      }
      if (_selectedPayment?.id == id) {
        final p = _selectedPayment!;
        _selectedPayment = PaymentModel(
          id: p.id,
          paymentCode: p.paymentCode,
          bookingId: p.bookingId,
          booking: p.booking,
          userId: p.userId,
          user: p.user,
          amount: p.amount,
          method: p.method,
          status: status,
          proofOfPayment: p.proofOfPayment,
          bankName: p.bankName,
          accountNumber: p.accountNumber,
          accountName: p.accountName,
          transactionId: p.transactionId,
          paidAt: p.paidAt,
        );
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // [ADMIN ONLY] Process refund
  Future<bool> refundPayment(String id, {
    double? refundAmount,
    String? refundReason,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _paymentService.refundPayment(id, refundAmount: refundAmount, refundReason: refundReason);

      // Update locally
      final index = _payments.indexWhere((x) => x.id == id);
      if (index != -1) {
        final p = _payments[index];
        _payments[index] = PaymentModel(
          id: p.id,
          paymentCode: p.paymentCode,
          bookingId: p.bookingId,
          booking: p.booking,
          userId: p.userId,
          user: p.user,
          amount: p.amount,
          method: p.method,
          status: 'refunded',
          proofOfPayment: p.proofOfPayment,
          bankName: p.bankName,
          accountNumber: p.accountNumber,
          accountName: p.accountName,
          transactionId: p.transactionId,
          paidAt: p.paidAt,
        );
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearErrorMessage() {
    _errorMessage = null;
    notifyListeners();
  }
}
