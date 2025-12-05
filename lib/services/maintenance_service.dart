import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/maintenance_log.dart';

class MaintenanceService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String collection = 'maintenance_logs';

  Future<void> addMaintenanceLog(MaintenanceLog log) async {
    await _db.collection(collection).add(log.toMap());
  }

  Stream<List<MaintenanceLog>> getMaintenanceLogs(String motorcycleId) {
    return _db
        .collection(collection)
        .where('motorcycleId', isEqualTo: motorcycleId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MaintenanceLog.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<List<MaintenanceLog>> getUpcomingMaintenance(
    String motorcycleId,
    double currentOdometer,
  ) async {
    final snapshot = await _db
        .collection(collection)
        .where('motorcycleId', isEqualTo: motorcycleId)
        .get();

    final logs = snapshot.docs
        .map((doc) => MaintenanceLog.fromMap(doc.data(), doc.id))
        .where((log) => 
            log.isOverdue(currentOdometer) || 
            log.isDueSoon(currentOdometer))
        .toList();

    logs.sort((a, b) {
      if (a.isOverdue(currentOdometer) && !b.isOverdue(currentOdometer)) return -1;
      if (!a.isOverdue(currentOdometer) && b.isOverdue(currentOdometer)) return 1;
      return 0;
    });

    return logs;
  }

  Future<void> deleteMaintenanceLog(String id) async {
    await _db.collection(collection).doc(id).delete();
  }

  Future<void> dismissMaintenanceAlert(String id) async {
    await _db.collection(collection).doc(id).update({'dismissed': true});
  }

}