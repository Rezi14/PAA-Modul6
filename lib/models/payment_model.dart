import 'booking_model.dart';
import 'user_model.dart';

class PaymentModel {
  final String id;
  final String paymentCode;
  final String bookingId;
  final BookingModel? booking; 
  final String userId;
  final UserModel? user;       
  final double amount;
  final String method; // transfer_bank, kartu_kredit, kartu_debit, e_wallet, tunai
  final String status; // pending, success, failed, refunded
  final String? proofOfPayment;
  final String? bankName;
  final String? accountNumber;
  final String? accountName;
  final String? transactionId;
  final DateTime? paidAt;

  PaymentModel({
    required this.id,
    required this.paymentCode,
    required this.bookingId,
    this.booking,
    required this.userId,
    this.user,
    required this.amount,
    required this.method,
    required this.status,
    this.proofOfPayment,
    this.bankName,
    this.accountNumber,
    this.accountName,
    this.transactionId,
    this.paidAt,
  });

  bool get isPending => status == 'pending';
  bool get isSuccess => status == 'success';
  bool get isFailed => status == 'failed';
  bool get isRefunded => status == 'refunded';

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    // Parse Booking
    String bookingId = '';
    BookingModel? booking;
    if (json['booking'] != null) {
      if (json['booking'] is String) {
        bookingId = json['booking'];
      } else if (json['booking'] is Map<String, dynamic>) {
        booking = BookingModel.fromJson(json['booking']);
        bookingId = booking.id;
      }
    }
    if (bookingId.isEmpty && json['bookingId'] != null) {
      bookingId = json['bookingId'];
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

    return PaymentModel(
      id: json['_id'] ?? '',
      paymentCode: json['paymentCode'] ?? '',
      bookingId: bookingId,
      booking: booking,
      userId: userId,
      user: user,
      amount: json['amount'] is num ? (json['amount'] as num).toDouble() : double.tryParse(json['amount'].toString()) ?? 0.0,
      method: json['method'] ?? 'transfer_bank',
      status: json['status'] ?? 'pending',
      proofOfPayment: json['proofOfPayment'],
      bankName: json['bankName'],
      accountNumber: json['accountNumber'],
      accountName: json['accountName'],
      transactionId: json['transactionId'],
      paidAt: json['paidAt'] != null ? DateTime.tryParse(json['paidAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'paymentCode': paymentCode,
      'booking': booking != null ? booking!.toJson() : bookingId,
      'user': user != null ? user!.toJson() : userId,
      'amount': amount,
      'method': method,
      'status': status,
      'proofOfPayment': proofOfPayment,
      'bankName': bankName,
      'accountNumber': accountNumber,
      'accountName': accountName,
      'transactionId': transactionId,
      'paidAt': paidAt?.toIso8601String(),
    };
  }
}
