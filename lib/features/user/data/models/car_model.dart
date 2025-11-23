class Car {
  final String id;
  final String title;
  final String brand;
  final String model;
  final int year;
  final int price;
  final int mileage;
  final String gearType;
  final String fuelType;
  final bool isNew;
  final List<String> images;
  final String description;
  final bool isActive;

  Car({
    required this.id,
    required this.title,
    required this.brand,
    required this.model,
    required this.year,
    required this.price,
    required this.mileage,
    required this.gearType,
    required this.fuelType,
    required this.isNew,
    required this.images,
    required this.description,
    required this.isActive,
  });

  Car copyWith({
    String? id,
    String? title,
    String? brand,
    String? model,
    int? year,
    int? price,
    int? mileage,
    String? gearType,
    String? fuelType,
    bool? isNew,
    List<String>? images,
    String? description,
    bool? isActive,
  }) {
    return Car(
      id: id ?? this.id,
      title: title ?? this.title,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      price: price ?? this.price,
      mileage: mileage ?? this.mileage,
      gearType: gearType ?? this.gearType,
      fuelType: fuelType ?? this.fuelType,
      isNew: isNew ?? this.isNew,
      images: images ?? this.images,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'brand': brand,
      'model': model,
      'year': year,
      'price': price,
      'mileage': mileage,
      'gearType': gearType,
      'fuelType': fuelType,
      'isNew': isNew,
      'images': images,
      'description': description,
      'isActive': isActive,
    };
  }

  factory Car.fromMap(Map<String, dynamic> map) {
    return Car(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      brand: map['brand']?.toString() ?? '',
      model: map['model']?.toString() ?? '',
      year: (map['year'] ?? 0) is int
          ? map['year'] as int
          : int.tryParse(map['year'].toString()) ?? 0,
      price: (map['price'] ?? 0) is int
          ? map['price'] as int
          : int.tryParse(map['price'].toString()) ?? 0,
      mileage: (map['mileage'] ?? 0) is int
          ? map['mileage'] as int
          : int.tryParse(map['mileage'].toString()) ?? 0,
      gearType: map['gearType']?.toString() ?? '',
      fuelType: map['fuelType']?.toString() ?? '',
      isNew: (map['isNew'] ?? false) as bool,
      images: (map['images'] is List)
          ? List<String>.from(
              (map['images'] as List).map((e) => e.toString()),
            )
          : <String>[],
      description: map['description']?.toString() ?? '',
      isActive: (map['isActive'] ?? true) as bool,
    );
  }
}
