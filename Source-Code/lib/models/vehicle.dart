class Vehicle {
  final String id;
  String manufacturer;
  String model;
  int year;
  String engineOrPowertrain;
  String fuelType;
  int odometerKm;

  Vehicle({
    required this.id,
    required this.manufacturer,
    required this.model,
    required this.year,
    required this.engineOrPowertrain,
    required this.fuelType,
    required this.odometerKm,
  });

  String get displayName => '$year $manufacturer $model';

  Map<String, dynamic> toJson() => {
        'id': id,
        'manufacturer': manufacturer,
        'model': model,
        'year': year,
        'engineOrPowertrain': engineOrPowertrain,
        'fuelType': fuelType,
        'odometerKm': odometerKm,
      };

  factory Vehicle.fromJson(Map<String, dynamic> json) => Vehicle(
        id: json['id'] as String,
        manufacturer: json['manufacturer'] as String? ?? '',
        model: json['model'] as String? ?? '',
        year: (json['year'] as num?)?.toInt() ?? 0,
        engineOrPowertrain: json['engineOrPowertrain'] as String? ?? '',
        fuelType: json['fuelType'] as String? ?? '',
        odometerKm: (json['odometerKm'] as num?)?.toInt() ?? 0,
      );

  Vehicle copyWith({
    String? manufacturer,
    String? model,
    int? year,
    String? engineOrPowertrain,
    String? fuelType,
    int? odometerKm,
  }) {
    return Vehicle(
      id: id,
      manufacturer: manufacturer ?? this.manufacturer,
      model: model ?? this.model,
      year: year ?? this.year,
      engineOrPowertrain: engineOrPowertrain ?? this.engineOrPowertrain,
      fuelType: fuelType ?? this.fuelType,
      odometerKm: odometerKm ?? this.odometerKm,
    );
  }
}
