class FuelLog {
  final String id;
  final String motorcycleId;
  final String userId;
  final double odometer;
  final double fuelAmount;
  final double pricePerLiter;
  final double totalCost;
  final String? gasStationName;
  final String? notes;
  final DateTime date;
  final double? fuelEfficiency;
  final double? costPerKm;

  FuelLog({
    required this.id,
    required this.motorcycleId,
    required this.userId,
    required this.odometer,
    required this.fuelAmount,
    required this.pricePerLiter,
    required this.totalCost,
    this.gasStationName,
    this.notes,
    required this.date,
    this.fuelEfficiency,
    this.costPerKm,
  });

  factory FuelLog.fromMap(Map<String, dynamic> map, String id) {
    return FuelLog(
      id: id,
      motorcycleId: map['motorcycleId'] ?? '',
      userId: map['userId'] ?? '',
      odometer: (map['odometer'] ?? 0).toDouble(),
      fuelAmount: (map['fuelAmount'] ?? 0).toDouble(),
      pricePerLiter: (map['pricePerLiter'] ?? 0).toDouble(),
      totalCost: (map['totalCost'] ?? 0).toDouble(),
      gasStationName: map['gasStationName'],
      notes: map['notes'],
      date: map['date']?.toDate() ?? DateTime.now(),
      fuelEfficiency: map['fuelEfficiency']?.toDouble(),
      costPerKm: map['costPerKm']?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'motorcycleId': motorcycleId,
      'userId': userId,
      'odometer': odometer,
      'fuelAmount': fuelAmount,
      'pricePerLiter': pricePerLiter,
      'totalCost': totalCost,
      'gasStationName': gasStationName,
      'notes': notes,
      'date': date,
      'fuelEfficiency': fuelEfficiency,
      'costPerKm': costPerKm,
    };
  }
}
