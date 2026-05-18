class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String? avatar;
  final Address? address;
  final DrivingLicense? drivingLicense;
  final bool isActive;
  final DateTime? createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.avatar,
    this.address,
    this.drivingLicense,
    required this.isActive,
    this.createdAt,
  });

  bool get isAdmin => role == 'admin';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      role: json['role'] ?? 'user',
      avatar: json['avatar'],
      address: json['address'] != null ? Address.fromJson(json['address']) : null,
      drivingLicense: json['drivingLicense'] != null ? DrivingLicense.fromJson(json['drivingLicense']) : null,
      isActive: json['isActive'] ?? true,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'avatar': avatar,
      'address': address?.toJson(),
      'drivingLicense': drivingLicense?.toJson(),
      'isActive': isActive,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}

class Address {
  final String? street;
  final String? city;
  final String? province;
  final String? zipCode;

  Address({
    this.street,
    this.city,
    this.province,
    this.zipCode,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      street: json['street'],
      city: json['city'],
      province: json['province'],
      zipCode: json['zipCode'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'street': street,
      'city': city,
      'province': province,
      'zipCode': zipCode,
    };
  }
}

class DrivingLicense {
  final String? number;
  final String? expiryDate;

  DrivingLicense({
    this.number,
    this.expiryDate,
  });

  factory DrivingLicense.fromJson(Map<String, dynamic> json) {
    return DrivingLicense(
      number: json['number'],
      expiryDate: json['expiryDate'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'expiryDate': expiryDate,
    };
  }
}
