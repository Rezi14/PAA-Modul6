import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../services/booking_service.dart';

class BookingProvider extends ChangeNotifier {
  final BookingService _bookingService = BookingService();

  List<BookingModel> _bookings = [];
  BookingModel? _selectedBooking;
  bool _isLoading = false;
  String? _errorMessage;

  List<BookingModel> get bookings => _bookings;
  BookingModel? get selectedBooking => _selectedBooking;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Fetch bookings (User own bookings or Admin all bookings)
  Future<void> fetchBookings({String? status}) async {
    _isLoading = true;
    _errorMessage = null;
    // Notify in microtask to prevent build phase loops
    Future.microtask(() => notifyListeners());

    try {
      _bookings = await _bookingService.getBookings(status: status);
      _bookings.sort((a, b) => b.id.compareTo(a.id));
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch booking details
  Future<void> fetchBookingDetail(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedBooking = await _bookingService.getBookingDetail(id);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create a new booking
  Future<BookingModel?> createBooking({
    required String carId,
    required DateTime startDate,
    required DateTime endDate,
    required String pickupLocation,
    required String returnLocation,
    String? notes,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final booking = await _bookingService.createBooking(
        carId: carId,
        startDate: startDate,
        endDate: endDate,
        pickupLocation: pickupLocation,
        returnLocation: returnLocation,
        notes: notes,
      );
      _bookings.insert(0, booking); // insert at top of list
      _isLoading = false;
      notifyListeners();
      return booking;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Cancel booking
  Future<bool> cancelBooking(String id, {String? reason}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _bookingService.cancelBooking(id, reason: reason);
      
      // Update locally
      final index = _bookings.indexWhere((x) => x.id == id);
      if (index != -1) {
        final b = _bookings[index];
        _bookings[index] = BookingModel(
          id: b.id,
          bookingCode: b.bookingCode,
          userId: b.userId,
          user: b.user,
          carId: b.carId,
          car: b.car,
          startDate: b.startDate,
          endDate: b.endDate,
          duration: b.duration,
          totalPrice: b.totalPrice,
          status: 'cancelled',
          pickupLocation: b.pickupLocation,
          returnLocation: b.returnLocation,
          notes: b.notes,
          paymentStatus: b.paymentStatus,
        );
      }
      if (_selectedBooking?.id == id) {
        final b = _selectedBooking!;
        _selectedBooking = BookingModel(
          id: b.id,
          bookingCode: b.bookingCode,
          userId: b.userId,
          user: b.user,
          carId: b.carId,
          car: b.car,
          startDate: b.startDate,
          endDate: b.endDate,
          duration: b.duration,
          totalPrice: b.totalPrice,
          status: 'cancelled',
          pickupLocation: b.pickupLocation,
          returnLocation: b.returnLocation,
          notes: b.notes,
          paymentStatus: b.paymentStatus,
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

  // [ADMIN ONLY] Confirm booking
  Future<bool> confirmBooking(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _bookingService.confirmBooking(id);

      // Update locally
      final index = _bookings.indexWhere((x) => x.id == id);
      if (index != -1) {
        final b = _bookings[index];
        _bookings[index] = BookingModel(
          id: b.id,
          bookingCode: b.bookingCode,
          userId: b.userId,
          user: b.user,
          carId: b.carId,
          car: b.car,
          startDate: b.startDate,
          endDate: b.endDate,
          duration: b.duration,
          totalPrice: b.totalPrice,
          status: 'confirmed',
          pickupLocation: b.pickupLocation,
          returnLocation: b.returnLocation,
          notes: b.notes,
          paymentStatus: b.paymentStatus,
        );
      }
      if (_selectedBooking?.id == id) {
        final b = _selectedBooking!;
        _selectedBooking = BookingModel(
          id: b.id,
          bookingCode: b.bookingCode,
          userId: b.userId,
          user: b.user,
          carId: b.carId,
          car: b.car,
          startDate: b.startDate,
          endDate: b.endDate,
          duration: b.duration,
          totalPrice: b.totalPrice,
          status: 'confirmed',
          pickupLocation: b.pickupLocation,
          returnLocation: b.returnLocation,
          notes: b.notes,
          paymentStatus: b.paymentStatus,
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

  // [ADMIN ONLY] Complete booking
  Future<bool> completeBooking(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _bookingService.completeBooking(id);

      // Update locally
      final index = _bookings.indexWhere((x) => x.id == id);
      if (index != -1) {
        final b = _bookings[index];
        _bookings[index] = BookingModel(
          id: b.id,
          bookingCode: b.bookingCode,
          userId: b.userId,
          user: b.user,
          carId: b.carId,
          car: b.car,
          startDate: b.startDate,
          endDate: b.endDate,
          duration: b.duration,
          totalPrice: b.totalPrice,
          status: 'completed',
          pickupLocation: b.pickupLocation,
          returnLocation: b.returnLocation,
          notes: b.notes,
          paymentStatus: b.paymentStatus,
        );
      }
      if (_selectedBooking?.id == id) {
        final b = _selectedBooking!;
        _selectedBooking = BookingModel(
          id: b.id,
          bookingCode: b.bookingCode,
          userId: b.userId,
          user: b.user,
          carId: b.carId,
          car: b.car,
          startDate: b.startDate,
          endDate: b.endDate,
          duration: b.duration,
          totalPrice: b.totalPrice,
          status: 'completed',
          pickupLocation: b.pickupLocation,
          returnLocation: b.returnLocation,
          notes: b.notes,
          paymentStatus: b.paymentStatus,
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
