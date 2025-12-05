import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/fuel_log.dart';

class FuelService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String collection = 'fuel_logs';

  Future<void> addFuelLog(FuelLog fuelLog) async {
    await _db.collection(collection).add(fuelLog.toMap());
  }

  Stream<List<FuelLog>> getFuelLogs(String motorcycleId) {
    return _db
        .collection(collection)
        .where('motorcycleId', isEqualTo: motorcycleId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => FuelLog.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<FuelLog?> getLastFuelLog(String motorcycleId) async {
    final snapshot = await _db
        .collection(collection)
        .where('motorcycleId', isEqualTo: motorcycleId)
        .orderBy('date', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    return FuelLog.fromMap(snapshot.docs.first.data(), snapshot.docs.first.id);
  }

  Future<double> getMonthlyFuelSpend(String motorcycleId, DateTime month) async {
    final startOfMonth = DateTime(month.year, month.month, 1);
    final endOfMonth = DateTime(month.year, month.month + 1, 0);

    final snapshot = await _db
        .collection(collection)
        .where('motorcycleId', isEqualTo: motorcycleId)
        .where('date', isGreaterThanOrEqualTo: startOfMonth)
        .where('date', isLessThanOrEqualTo: endOfMonth)
        .get();

    double total = 0;
    for (var doc in snapshot.docs) {
      total += (doc.data()['totalCost'] ?? 0).toDouble();
    }
    return total;
  }

  Future<void> deleteFuelLog(String id) async {
    await _db.collection(collection).doc(id).delete();
  }
}
