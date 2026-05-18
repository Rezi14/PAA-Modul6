import '../models/car_model.dart';
import 'api_service.dart';

class CarService {
  final ApiService _apiService = ApiService();

  // Fetch cars with optional query parameters
  Future<Map<String, dynamic>> getCars({
    int page = 1,
    int limit = 100,
    String? type,
    String? brand,
    String? transmission,
    String? fuel,
    double? minPrice,
    double? maxPrice,
    int? seats,
    bool? isAvailable,
    String? location,
    String? search,
    String? sort,
  }) async {
    // Construct query parameters
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };

    if (type != null && type.isNotEmpty) queryParams['type'] = type;
    if (brand != null && brand.isNotEmpty) queryParams['brand'] = brand;
    if (transmission != null && transmission.isNotEmpty) queryParams['transmission'] = transmission;
    if (fuel != null && fuel.isNotEmpty) queryParams['fuel'] = fuel;
    if (minPrice != null) queryParams['minPrice'] = minPrice.round().toString();
    if (maxPrice != null) queryParams['maxPrice'] = maxPrice.round().toString();
    if (seats != null) queryParams['seats'] = seats.toString();
    if (isAvailable != null) queryParams['isAvailable'] = isAvailable.toString();
    if (location != null && location.isNotEmpty) queryParams['location'] = location;
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (sort != null && sort.isNotEmpty) queryParams['sort'] = sort;

    // Convert query parameters map to query string
    final queryString = Uri(queryParameters: queryParams).query;
    final endpoint = '/api/cars?$queryString';

    final response = await _apiService.get(endpoint);
    if (response['success'] == true && response['data'] != null) {
      final dynamic data = response['data'];
      final List<dynamic> listJson;
      if (data is List) {
        listJson = data;
      } else if (data is Map && data['cars'] is List) {
        listJson = data['cars'];
      } else {
        throw Exception('Format data mobil tidak valid.');
      }
      
      final cars = listJson.map((x) => CarModel.fromJson(x)).toList();
      
      return {
        'cars': cars,
        'pagination': response['pagination'],
      };
    }
    throw Exception('Gagal memuat daftar mobil.');
  }

  // Get detail of a single car
  Future<CarModel> getCarDetail(String carId) async {
    final response = await _apiService.get('/api/cars/$carId');
    if (response['success'] == true && response['data'] != null) {
      final data = response['data'];
      return CarModel.fromJson(data['car']);
    }
    throw Exception('Mobil tidak ditemukan.');
  }

  // Check if a car is available for a specific date range
  Future<Map<String, dynamic>> checkAvailability({
    required String carId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final startStr = startDate.toIso8601String().substring(0, 10);
    final endStr = endDate.toIso8601String().substring(0, 10);
    
    final response = await _apiService.get(
      '/api/cars/$carId/availability?startDate=$startStr&endDate=$endStr'
    );

    if (response['success'] == true && response['data'] != null) {
      final data = response['data'];
      return {
        'isAvailable': data['isAvailable'] ?? false,
        'duration': data['duration'] ?? 0,
        'estimatedPrice': data['estimatedPrice'] is num ? (data['estimatedPrice'] as num).toDouble() : 0.0,
      };
    }
    throw Exception('Gagal memeriksa ketersediaan mobil.');
  }

  // [ADMIN ONLY] Add a new car
  Future<CarModel> createCar(CarModel car) async {
    final response = await _apiService.post('/api/cars', car.toJson());
    if (response['success'] == true && response['data'] != null) {
      final data = response['data'];
      return CarModel.fromJson(data['car'] ?? data);
    }
    throw Exception('Gagal menambahkan mobil baru.');
  }

  // [ADMIN ONLY] Update existing car details
  Future<CarModel> updateCar(String carId, CarModel car) async {
    final response = await _apiService.put('/api/cars/$carId', car.toJson());
    if (response['success'] == true && response['data'] != null) {
      final data = response['data'];
      return CarModel.fromJson(data['car'] ?? data);
    }
    throw Exception('Gagal memperbarui mobil.');
  }

  // [ADMIN ONLY] Delete a car
  Future<void> deleteCar(String carId) async {
    final response = await _apiService.delete('/api/cars/$carId');
    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Gagal menghapus mobil.');
    }
  }
}
