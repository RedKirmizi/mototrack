import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/motorcycle.dart';

class MotorcycleService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String collection = 'motorcycles';

  Future<void> addMotorcycle(Motorcycle motorcycle) async {
    await _db.collection(collection).add(motorcycle.toMap());
  }

  Stream<List<Motorcycle>> getMotorcycles(String userId) {
    print('Fetching motorcycles for userId: $userId');
    return _db
        .collection(collection)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          print('Snapshot received with ${snapshot.docs.length} documents');
          final motorcycles = snapshot.docs.map((doc) {
            print('Document data: ${doc.data()}');
            return Motorcycle.fromMap(doc.data(), doc.id);
          }).toList();
          motorcycles.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return motorcycles;
        });
  }

  Future<void> updateMotorcycle(String id, Map<String, dynamic> data) async {
    await _db.collection(collection).doc(id).update(data);
  }

  Future<void> updateOdometer(String id, double odometer) async {
    await _db.collection(collection).doc(id).update({
      'totalOdometer': odometer,
    });
  }

  // Future<void> deleteMotorcycle(String id) async {
  //   await _db.collection(collection).doc(id).delete();
  // }

  Future<void> deleteMotorcycleWithLogs(String motorcycleId) async {
    final batch = FirebaseFirestore.instance.batch();

    // Delete the motorcycle
    final motorcycleRef = _db.collection(collection).doc(motorcycleId);
    batch.delete(motorcycleRef);

    // Delete fuel logs
    final fuelLogs = await _db
        .collection('fuel_logs')
        .where('motorcycleId', isEqualTo: motorcycleId)
        .get();
    for (var doc in fuelLogs.docs) {
      batch.delete(doc.reference);
    }

    // Delete maintenance logs
    final maintenanceLogs = await _db
        .collection('maintenance_logs')
        .where('motorcycleId', isEqualTo: motorcycleId)
        .get();
    for (var doc in maintenanceLogs.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }

}
