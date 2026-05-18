import 'package:flutter/material.dart';
import '../models/car_model.dart';
import '../services/car_service.dart';

class CarProvider extends ChangeNotifier {
  final CarService _carService = CarService();

  List<CarModel> _cars = [];
  CarModel? _selectedCar;
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _pagination;

  // Active filters in memory
  String _searchQuery = '';
  String? _selectedType;
  String? _selectedTransmission;
  double? _minPrice;
  double? _maxPrice;
  int? _selectedSeats;
  bool? _isAvailableOnly;

  List<CarModel> get cars => _cars;
  CarModel? get selectedCar => _selectedCar;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get pagination => _pagination;

  // Filter Getters
  String get searchQuery => _searchQuery;
  String? get selectedType => _selectedType;
  String? get selectedTransmission => _selectedTransmission;
  double? get minPrice => _minPrice;
  double? get maxPrice => _maxPrice;
  int? get selectedSeats => _selectedSeats;
  bool? get isAvailableOnly => _isAvailableOnly;

  // Setters for filters that automatically trigger fetchCars
  void setSearchQuery(String query) {
    _searchQuery = query;
    fetchCars();
  }

  void setType(String? type) {
    _selectedType = type;
    fetchCars();
  }

  void setTransmission(String? trans) {
    _selectedTransmission = trans;
    fetchCars();
  }

  void setPriceRange(double? min, double? max) {
    _minPrice = min;
    _maxPrice = max;
    fetchCars();
  }

  void setSeats(int? seats) {
    _selectedSeats = seats;
    fetchCars();
  }

  void setAvailableOnly(bool? avail) {
    _isAvailableOnly = avail;
    fetchCars();
  }

  // Clear all filters
  void clearFilters() {
    _searchQuery = '';
    _selectedType = null;
    _selectedTransmission = null;
    _minPrice = null;
    _maxPrice = null;
    _selectedSeats = null;
    _isAvailableOnly = null;
    fetchCars();
  }

  // Fetch all cars matching active filters
  Future<void> fetchCars({int page = 1}) async {
    _isLoading = true;
    _errorMessage = null;
    // Debounce state notifying to avoid rebuild loops during user typing
    Future.microtask(() => notifyListeners());

    try {
      final result = await _carService.getCars(
        page: page,
        limit: 20,
        search: _searchQuery.isEmpty ? null : _searchQuery,
        type: _selectedType,
        transmission: _selectedTransmission,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        seats: _selectedSeats,
        isAvailable: _isAvailableOnly,
      );
      _cars = result['cars'] ?? [];
      _cars.sort((a, b) => b.id.compareTo(a.id));
      _pagination = result['pagination'];
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch detail of a single car
  Future<void> fetchCarDetail(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedCar = await _carService.getCarDetail(id);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Check if selected car is available for dates
  Future<Map<String, dynamic>?> checkCarAvailability(String carId, DateTime start, DateTime end) async {
    _errorMessage = null;
    try {
      return await _carService.checkAvailability(
        carId: carId,
        startDate: start,
        endDate: end,
      );
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // [ADMIN] Create a car
  Future<bool> createCar(CarModel car) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newCar = await _carService.createCar(car);
      _cars.insert(0, newCar); // add to the top of list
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

  // [ADMIN] Update a car
  Future<bool> updateCar(String carId, CarModel car) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _carService.updateCar(carId, car);
      final index = _cars.indexWhere((x) => x.id == carId);
      if (index != -1) {
        _cars[index] = updated;
      }
      if (_selectedCar?.id == carId) {
        _selectedCar = updated;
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

  // [ADMIN] Delete a car
  Future<bool> deleteCar(String carId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _carService.deleteCar(carId);
      _cars.removeWhere((x) => x.id == carId);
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
