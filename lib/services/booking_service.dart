import '../models/booking_model.dart';
import 'api_service.dart';

class BookingService {
  final ApiService _apiService = ApiService();

  // Fetch bookings with pagination and status filters (Traverse and merge pages to avoid CORS high-limit server crashes)
  Future<List<BookingModel>> getBookings({
    int limit = 10,
    String? status,
  }) async {
    final List<BookingModel> allBookings = [];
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
      final response = await _apiService.get('/api/bookings?$queryString');

      if (response['success'] == true && response['data'] != null) {
        final dynamic data = response['data'];
        final List<dynamic> listJson;
        if (data is List) {
          listJson = data;
        } else if (data is Map && data['bookings'] is List) {
          listJson = data['bookings'];
        } else {
          throw Exception('Format data sewa tidak valid.');
        }

        final pageBookings = listJson.map((x) => BookingModel.fromJson(x)).toList();
        allBookings.addAll(pageBookings);

        if (pageBookings.length < limit) {
          hasMore = false;
        } else {
          currentPage++;
        }
      } else {
        hasMore = false;
      }
    }

    return allBookings;
  }

  // Create a new booking
  Future<BookingModel> createBooking({
    required String carId,
    required DateTime startDate,
    required DateTime endDate,
    required String pickupLocation,
    required String returnLocation,
    String? notes,
  }) async {
    final startStr = startDate.toIso8601String().substring(0, 10);
    final endStr = endDate.toIso8601String().substring(0, 10);

    final response = await _apiService.post('/api/bookings', {
      'car': carId,
      'startDate': startStr,
      'endDate': endStr,
      'pickupLocation': pickupLocation,
      'returnLocation': returnLocation,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    });

    if (response['success'] == true && response['data'] != null) {
      final data = response['data'];
      return BookingModel.fromJson(data['booking'] ?? data);
    }
    throw Exception(response['message'] ?? 'Gagal membuat pesanan sewa.');
  }

  // Fetch detail of a single booking
  Future<BookingModel> getBookingDetail(String bookingId) async {
    final response = await _apiService.get('/api/bookings/$bookingId');
    if (response['success'] == true && response['data'] != null) {
      final data = response['data'];
      return BookingModel.fromJson(data['booking'] ?? data);
    }
    throw Exception('Pemesanan tidak ditemukan.');
  }

  // Cancel booking
  Future<void> cancelBooking(String bookingId, {String? reason}) async {
    final response = await _apiService.put(
      '/api/bookings/$bookingId/cancel',
      {
        if (reason != null && reason.isNotEmpty) 'reason': reason,
      },
    );
    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Gagal membatalkan pemesanan.');
    }
  }

  // [ADMIN ONLY] Confirm booking
  Future<void> confirmBooking(String bookingId) async {
    final response = await _apiService.put('/api/bookings/$bookingId/confirm', {});
    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Gagal mengonfirmasi pemesanan.');
    }
  }

  // [ADMIN ONLY] Complete booking
  Future<void> completeBooking(String bookingId) async {
    final response = await _apiService.put('/api/bookings/$bookingId/complete', {});
    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Gagal menyelesaikan pemesanan.');
    }
  }
}
