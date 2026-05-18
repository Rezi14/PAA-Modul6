import '../models/payment_model.dart';
import 'api_service.dart';

class PaymentService {
  final ApiService _apiService = ApiService();

  // Fetch payments with filters (Traverse and merge pages to avoid CORS high-limit server crashes)
  Future<List<PaymentModel>> getPayments({
    int limit = 10,
    String? status,
  }) async {
    final List<PaymentModel> allPayments = [];
    int currentPage = 1;
    bool hasMore = true;

    while (hasMore && currentPage <= 10) { // Safety cap of 10 pages (100 items)
      final queryParams = <String, String>{
        'page': currentPage.toString(),
        'limit': limit.toString(),
      };
      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }

      final queryString = Uri(queryParameters: queryParams).query;
      final response = await _apiService.get('/api/payments?$queryString');

      if (response['success'] == true && response['data'] != null) {
        final dynamic data = response['data'];
        final List<dynamic> listJson;
        if (data is List) {
          listJson = data;
        } else if (data is Map && data['payments'] is List) {
          listJson = data['payments'];
        } else {
          throw Exception('Format data pembayaran tidak valid.');
        }

        final pagePayments = listJson.map((x) => PaymentModel.fromJson(x)).toList();
        allPayments.addAll(pagePayments);

        if (pagePayments.length < limit) {
          hasMore = false;
        } else {
          currentPage++;
        }
      } else {
        hasMore = false;
      }
    }

    return allPayments;
  }

  // Create a new payment record (submit bank transfer proof)
  Future<PaymentModel> createPayment({
    required String bookingId,
    required String method,
    required String bankName,
    required String accountNumber,
    required String accountName,
    String? transactionId,
    String? proofOfPayment,
    String? notes,
  }) async {
    final response = await _apiService.post('/api/payments', {
      'bookingId': bookingId,
      'method': method,
      'bankName': bankName,
      'accountNumber': accountNumber,
      'accountName': accountName,
      if (transactionId != null && transactionId.isNotEmpty) 'transactionId': transactionId,
      if (proofOfPayment != null && proofOfPayment.isNotEmpty) 'proofOfPayment': proofOfPayment,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    });

    if (response['success'] == true && response['data'] != null) {
      final data = response['data'];
      return PaymentModel.fromJson(data['payment'] ?? data);
    }
    throw Exception(response['message'] ?? 'Gagal membuat pembayaran.');
  }

  // Fetch detail of a single payment
  Future<PaymentModel> getPaymentDetail(String paymentId) async {
    final response = await _apiService.get('/api/payments/$paymentId');
    if (response['success'] == true && response['data'] != null) {
      final data = response['data'];
      return PaymentModel.fromJson(data['payment'] ?? data);
    }
    throw Exception('Pembayaran tidak ditemukan.');
  }

  // [ADMIN ONLY] Verify payment
  Future<void> verifyPayment(String paymentId, {
    required String status, // success or failed
    String? notes,
  }) async {
    final response = await _apiService.put(
      '/api/payments/$paymentId/verify',
      {
        'status': status,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
    );
    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Gagal memverifikasi pembayaran.');
    }
  }

  // [ADMIN ONLY] Process refund
  Future<void> refundPayment(String paymentId, {
    double? refundAmount,
    String? refundReason,
  }) async {
    final Map<String, dynamic> body = {};
    if (refundAmount != null) {
      body['refundAmount'] = refundAmount;
    }
    if (refundReason != null && refundReason.isNotEmpty) {
      body['refundReason'] = refundReason;
    }

    final response = await _apiService.put(
      '/api/payments/$paymentId/refund',
      body,
    );
    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Gagal memproses refund.');
    }
  }
}
