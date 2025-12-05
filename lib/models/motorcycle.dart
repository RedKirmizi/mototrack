class Motorcycle {
  final String id;
  final String userId;
  final String model;
  final int year;
  final String engineDisplacement;
  final String fuelType;
  final double totalOdometer;
  final DateTime createdAt;

  Motorcycle({
    required this.id,
    required this.userId,
    required this.model,
    required this.year,
    required this.engineDisplacement,
    required this.fuelType,
    required this.totalOdometer,
    required this.createdAt,
  });

  factory Motorcycle.fromMap(Map<String, dynamic> map, String id) {
    return Motorcycle(
      id: id,
      userId: map['userId'] ?? '',
      model: map['model'] ?? '',
      year: map['year'] ?? 0,
      engineDisplacement: map['engineDisplacement'] ?? '',
      fuelType: map['fuelType'] ?? '',
      totalOdometer: (map['totalOdometer'] ?? 0).toDouble(),
      createdAt: map['createdAt']?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'model': model,
      'year': year,
      'engineDisplacement': engineDisplacement,
      'fuelType': fuelType,
      'totalOdometer': totalOdometer,
      'createdAt': createdAt,
    };
  }
}