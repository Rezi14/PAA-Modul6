import 'user_model.dart';
import 'car_model.dart';

class BookingModel {
  final String id;
  final String bookingCode;
  final String userId;
  final UserModel? user; 
  final String carId;
  final CarModel? car;   
  final DateTime startDate;
  final DateTime endDate;
  final int duration;
  final double totalPrice;
  final String status; // pending, confirmed, completed, cancelled
  final String pickupLocation;
  final String returnLocation;
  final String? notes;
  final String paymentStatus; // unpaid, paid, refunded

  BookingModel({
    required this.id,
    required this.bookingCode,
    required this.userId,
    this.user,
    required this.carId,
    this.car,
    required this.startDate,
    required this.endDate,
    required this.duration,
    required this.totalPrice,
    required this.status,
    required this.pickupLocation,
    required this.returnLocation,
    this.notes,
    required this.paymentStatus,
  });

  bool get isUnpaid => paymentStatus == 'unpaid';
  bool get isPaid => paymentStatus == 'paid';
  bool get isRefunded => paymentStatus == 'refunded';

  bool get isPending => status == 'pending';
  bool get isConfirmed => status == 'confirmed';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    // Parse Car
    String carId = '';
    CarModel? car;
    if (json['car'] != null) {
      if (json['car'] is String) {
        carId = json['car'];
      } else if (json['car'] is Map<String, dynamic>) {
        car = CarModel.fromJson(json['car']);
        carId = car.id;
      }
    }
    if (carId.isEmpty && json['carId'] != null) {
      carId = json['carId'];
    }

    // Parse User
    String userId = '';
    UserModel? user;
    if (json['user'] != null) {
      if (json['user'] is String) {
        userId = json['user'];
      } else if (json['user'] is Map<String, dynamic>) {
        user = UserModel.fromJson(json['user']);
        userId = user.id;
      }
    }
    if (userId.isEmpty && json['userId'] != null) {
      userId = json['userId'];
    }

    return BookingModel(
      id: json['_id'] ?? '',
      bookingCode: json['bookingCode'] ?? '',
      userId: userId,
      user: user,
      carId: carId,
      car: car,
      startDate: json['startDate'] != null ? DateTime.parse(json['startDate']) : DateTime.now(),
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : DateTime.now(),
      duration: json['duration'] is int ? json['duration'] : int.tryParse(json['duration'].toString()) ?? 0,
      totalPrice: json['totalPrice'] is num ? (json['totalPrice'] as num).toDouble() : double.tryParse(json['totalPrice'].toString()) ?? 0.0,
      status: json['status'] ?? 'pending',
      pickupLocation: json['pickupLocation'] ?? '',
      returnLocation: json['returnLocation'] ?? '',
      notes: json['notes'],
      paymentStatus: json['paymentStatus'] ?? 'unpaid',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'bookingCode': bookingCode,
      'user': user != null ? user!.toJson() : userId,
      'car': car != null ? car!.toJson() : carId,
      'startDate': startDate.toIso8601String().substring(0, 10), // yyyy-MM-dd
      'endDate': endDate.toIso8601String().substring(0, 10),     // yyyy-MM-dd
      'duration': duration,
      'totalPrice': totalPrice,
      'status': status,
      'pickupLocation': pickupLocation,
      'returnLocation': returnLocation,
      'notes': notes,
      'paymentStatus': paymentStatus,
    };
  }
}
