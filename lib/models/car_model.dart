class CarModel {
  final String id;
  final String name;
  final String brand;
  final String? model;
  final String type;
  final int year;
  final String licensePlate;
  final String? color;
  final double pricePerDay;
  final int seats;
  final String transmission;
  final String fuel;
  final double? mileage;
  final List<String> images;
  final List<String> features;
  final bool isAvailable;
  final String? location;
  final double? rating;
  final int? totalReviews;

  CarModel({
    required this.id,
    required this.name,
    required this.brand,
    this.model,
    required this.type,
    required this.year,
    required this.licensePlate,
    this.color,
    required this.pricePerDay,
    required this.seats,
    required this.transmission,
    required this.fuel,
    this.mileage,
    required this.images,
    required this.features,
    required this.isAvailable,
    this.location,
    this.rating,
    this.totalReviews,
  });

  factory CarModel.fromJson(Map<String, dynamic> json) {
    return CarModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      brand: json['brand'] ?? '',
      model: json['model'],
      type: json['type'] ?? 'mpv',
      year: json['year'] is int ? json['year'] : int.tryParse(json['year'].toString()) ?? 2020,
      licensePlate: json['licensePlate'] ?? '',
      color: json['color'],
      pricePerDay: json['pricePerDay'] is num ? (json['pricePerDay'] as num).toDouble() : double.tryParse(json['pricePerDay'].toString()) ?? 0.0,
      seats: json['seats'] is int ? json['seats'] : int.tryParse(json['seats'].toString()) ?? 5,
      transmission: json['transmission'] ?? 'manual',
      fuel: json['fuel'] ?? 'bensin',
      mileage: json['mileage'] is num ? (json['mileage'] as num).toDouble() : null,
      images: json['images'] != null ? List<String>.from(json['images']) : [],
      features: json['features'] != null ? List<String>.from(json['features']) : [],
      isAvailable: json['isAvailable'] ?? true,
      location: json['location'],
      rating: json['rating'] is num ? (json['rating'] as num).toDouble() : null,
      totalReviews: json['totalReviews'] is int ? json['totalReviews'] : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'name': name,
      'brand': brand,
      'type': type,
      'year': year,
      'licensePlate': licensePlate,
      'pricePerDay': pricePerDay,
      'seats': seats,
      'transmission': transmission,
      'fuel': fuel,
      'isAvailable': isAvailable,
      'images': images,
      'features': features,
    };

    if (id.isNotEmpty) {
      data['_id'] = id;
    }
    if (model != null) {
      data['model'] = model;
    }
    if (color != null) {
      data['color'] = color;
    }
    if (mileage != null) {
      data['mileage'] = mileage;
    }
    if (location != null) {
      data['location'] = location;
    }
    if (rating != null) {
      data['rating'] = rating;
    }
    if (totalReviews != null) {
      data['totalReviews'] = totalReviews;
    }

    return data;
  }
}
