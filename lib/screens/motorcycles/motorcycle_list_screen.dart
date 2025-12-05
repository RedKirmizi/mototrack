import 'package:flutter/material.dart';
import '../../models/motorcycle.dart';
import '../../services/auth_service.dart';
import '../../services/motorcycle_service.dart';
import 'add_motorcycle_screen.dart';

class MotorcycleListScreen extends StatelessWidget {
  const MotorcycleListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = AuthService().currentUser?.uid ?? '';
    final motorcycleService = MotorcycleService();

    return Scaffold(
      appBar: AppBar(title: const Text('My Motorcycles')),
      body: StreamBuilder<List<Motorcycle>>(
        stream: motorcycleService.getMotorcycles(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.motorcycle, size: 80, color: Color(0xFFb1a7a6)),
                  SizedBox(height: 16),
                  Text('No motorcycles yet', style: TextStyle(fontSize: 20)),
                  SizedBox(height: 8),
                  Text('Add your first motorcycle', style: TextStyle(color: Color(0xFFb1a7a6))),
                ],
              ),
            );
          }

          final motorcycles = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: motorcycles.length,
            itemBuilder: (context, index) {
              final motorcycle = motorcycles[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFa4161a),
                    child: Icon(Icons.motorcycle, color: Colors.white),
                  ),
                  title: Text(motorcycle.model, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Year: ${motorcycle.year}'),
                      Text('Displacement: ${motorcycle.engineDisplacement}'),
                      Text('Fuel: ${motorcycle.fuelType}'),
                      Text('Odometer: ${motorcycle.totalOdometer.toStringAsFixed(0)} km'),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Color(0xFFB1A7A6)),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddMotorcycleScreen(motorcycle: motorcycle),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Color(0xFFa4161a)),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Delete Motorcycle'),
                              content: const Text('Are you sure? This will delete all motorcycle data.'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            // await motorcycleService.deleteMotorcycle(motorcycle.id);
                            await motorcycleService.deleteMotorcycleWithLogs(motorcycle.id);
                          }
                        },
                      ),
                    ],
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddMotorcycleScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
