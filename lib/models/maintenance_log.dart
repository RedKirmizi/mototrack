class MaintenanceLog {
  final String id;
  final String motorcycleId;
  final String userId;
  final String maintenanceType;
  final double odometer;
  final double? cost;
  final String? notes;
  final String? partsReplaced;
  final DateTime date;
  final double? nextDueKm;
  final DateTime? nextDueDate;
  final bool dismissed; // for dismissed alerts in dashboard

  MaintenanceLog({
    required this.id,
    required this.motorcycleId,
    required this.userId,
    required this.maintenanceType,
    required this.odometer,
    this.cost,
    this.notes,
    this.partsReplaced,
    required this.date,
    this.nextDueKm,
    this.nextDueDate,
    this.dismissed = false,
  });

  factory MaintenanceLog.fromMap(Map<String, dynamic> map, String id) {
    return MaintenanceLog(
      id: id,
      motorcycleId: map['motorcycleId'] ?? '',
      userId: map['userId'] ?? '',
      maintenanceType: map['maintenanceType'] ?? '',
      odometer: (map['odometer'] ?? 0).toDouble(),
      cost: map['cost']?.toDouble(),
      notes: map['notes'],
      partsReplaced: map['partsReplaced'],
      date: map['date']?.toDate() ?? DateTime.now(),
      nextDueKm: map['nextDueKm']?.toDouble(),
      nextDueDate: map['nextDueDate']?.toDate(),
      dismissed: map['dismissed'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'motorcycleId': motorcycleId,
      'userId': userId,
      'maintenanceType': maintenanceType,
      'odometer': odometer,
      'cost': cost,
      'notes': notes,
      'partsReplaced': partsReplaced,
      'date': date,
      'nextDueKm': nextDueKm,
      'nextDueDate': nextDueDate,
      'dismissed': dismissed,
    };
  }

  bool isOverdue(double currentOdometer) {
    if (nextDueKm != null && currentOdometer >= nextDueKm!) return true;
    if (nextDueDate != null && DateTime.now().isAfter(nextDueDate!)) return true;
    return false;
  }

  bool isDueSoon(double currentOdometer, {double threshold = 500}) {
    if (nextDueKm != null && 
        currentOdometer >= (nextDueKm! - threshold) && 
        currentOdometer < nextDueKm!) return true;
    if (nextDueDate != null) {
      final daysUntilDue = nextDueDate!.difference(DateTime.now()).inDays;
      if (daysUntilDue > 0 && daysUntilDue <= 7) return true;
    }
    return false;
  }
}