import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/motorcycle.dart';
import '../../models/fuel_log.dart';
import '../../models/maintenance_log.dart';
import '../../services/auth_service.dart';
import '../../services/motorcycle_service.dart';
import '../../services/fuel_service.dart';
import '../../services/maintenance_service.dart';
import '../../providers/app_state.dart';
import '../motorcycles/motorcycle_list_screen.dart';
import '../fuel/fuel_log_screen.dart';
import '../maintenance/maintenance_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _motorcycleService = MotorcycleService();
  final _fuelService = FuelService();
  final _maintenanceService = MaintenanceService();

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final userId = AuthService().currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('MotoTrack Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService().signOut();
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Motorcycle>>(
        stream: _motorcycleService.getMotorcycles(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState(context);
          }

          final motorcycles = snapshot.data!;
          if (appState.selectedMotorcycle == null && motorcycles.isNotEmpty) {
            Future.microtask(() => appState.selectMotorcycle(motorcycles.first));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildMotorcycleSelector(motorcycles, appState),
                const SizedBox(height: 24),
                if (appState.selectedMotorcycle != null) ...[
                  _buildQuickStats(appState.selectedMotorcycle!),
                  const SizedBox(height: 24),
                  _buildMaintenanceAlerts(appState.selectedMotorcycle!),
                  const SizedBox(height: 24),
                  _buildQuickActions(context),
                ],
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MotorcycleListScreen()),
          );
        },
        child: const Icon(Icons.motorcycle),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.motorcycle,
            size: 100,
            color: Color(0xFFb1a7a6),
          ),
          const SizedBox(height: 24),
          const Text(
            'No motorcycles yet',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add your first motorcycle to get started',
            style: TextStyle(color: Color(0xFFb1a7a6)),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MotorcycleListScreen()),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Motorcycle'),
          ),
        ],
      ),
    );
  }

  Widget _buildMotorcycleSelector(List<Motorcycle> motorcycles, AppState appState) {
    // Find the selected motorcycle in the current list by ID
    Motorcycle? selectedInList;
    if (appState.selectedMotorcycle != null) {
      try {
        selectedInList = motorcycles.firstWhere(
          (m) => m.id == appState.selectedMotorcycle!.id,
        );
      } catch (e) {
        // If not found, select the first one
        if (motorcycles.isNotEmpty) {
          Future.microtask(() => appState.selectMotorcycle(motorcycles.first));
        }
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Motorcycle',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: selectedInList?.id ?? motorcycles.first.id,
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: motorcycles.map((motorcycle) {
                return DropdownMenuItem(
                  value: motorcycle.id,
                  child: Text('${motorcycle.model} (${motorcycle.year})'),
                );
              }).toList(),
              onChanged: (motorcycleId) {
                if (motorcycleId != null) {
                  final selected = motorcycles.firstWhere((m) => m.id == motorcycleId);
                  appState.selectMotorcycle(selected);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats(Motorcycle motorcycle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Stats',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Odometer',
                '${NumberFormat('#,##0').format(motorcycle.totalOdometer)} km',
                Icons.speed,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StreamBuilder<List<FuelLog>>(
                stream: _fuelService.getFuelLogs(motorcycle.id),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return _buildStatCard('Avg Efficiency', 'N/A', Icons.local_gas_station);
                  }
                  final logs = snapshot.data!
                      .where((log) => log.fuelEfficiency != null)
                      .toList();
                  if (logs.isEmpty) {
                    return _buildStatCard('Avg Efficiency', 'N/A', Icons.local_gas_station);
                  }
                  final avgEfficiency = logs
                      .map((log) => log.fuelEfficiency!)
                      .reduce((a, b) => a + b) / logs.length;
                  return _buildStatCard(
                    'Avg Efficiency',
                    '${avgEfficiency.toStringAsFixed(2)} km/L',
                    Icons.local_gas_station,
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FutureBuilder<double>(
          future: _fuelService.getMonthlyFuelSpend(motorcycle.id, DateTime.now()),
          builder: (context, snapshot) {
            final spend = snapshot.data ?? 0;
            return _buildStatCard(
              'Monthly Fuel Spend',
              '₱${NumberFormat('#,##0.00').format(spend)}',
              Icons.attach_money,
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: const Color(0xFFa4161a)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFb1a7a6),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaintenanceAlerts(Motorcycle motorcycle) {
  return StreamBuilder<List<MaintenanceLog>>(
    stream: _maintenanceService.getMaintenanceLogs(motorcycle.id),
    builder: (context, snapshot) {
      if (!snapshot.hasData || snapshot.data!.isEmpty) {
        return const SizedBox.shrink();
      }

      final upcomingMaintenance = snapshot.data!
          .where((log) =>
              !log.dismissed &&
              (log.isOverdue(motorcycle.totalOdometer) ||
                  log.isDueSoon(motorcycle.totalOdometer)))
          .toList();

      if (upcomingMaintenance.isEmpty) return const SizedBox.shrink();

      upcomingMaintenance.sort((a, b) {
        if (a.isOverdue(motorcycle.totalOdometer) &&
            !b.isOverdue(motorcycle.totalOdometer)) return -1;
        if (!a.isOverdue(motorcycle.totalOdometer) &&
            b.isOverdue(motorcycle.totalOdometer)) return 1;
        return 0;
      });

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Maintenance Alerts',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...upcomingMaintenance.take(3).map((log) {
            final isOverdue = log.isOverdue(motorcycle.totalOdometer);
            return Card(
              color: isOverdue
                  ? const Color(0xFFa4161a).withValues(alpha: 0.2)
                  : const Color(0xFF161a1d),
              child: ListTile(
                leading: Icon(
                  isOverdue ? Icons.warning : Icons.info_outline,
                  color: isOverdue ? const Color(0xFFa4161a) : Colors.orange,
                ),
                title: Text(log.maintenanceType),
                subtitle: Text(
                  log.nextDueKm != null
                      ? 'Due at ${NumberFormat('#,##0').format(log.nextDueKm)} km'
                      : log.nextDueDate != null
                          ? 'Due on ${DateFormat('MMM d, y').format(log.nextDueDate!)}'
                          : 'Schedule maintenance',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isOverdue ? 'OVERDUE' : 'DUE SOON',
                      style: TextStyle(
                        color: isOverdue ? const Color(0xFFa4161a) : Colors.orange,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      tooltip: 'Dismiss Alert',
                      onPressed: () async {
                        await _maintenanceService.dismissMaintenanceAlert(log.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${log.maintenanceType} alert dismissed'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      );
    },
  );
}


  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                'Fuel Log',
                Icons.local_gas_station,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FuelLogScreen()),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                'Maintenance',
                Icons.build,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MaintenanceScreen()),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton(String label, IconData icon, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 20),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32),
          const SizedBox(height: 8),
          Text(label),
        ],
      ),
    );
  }
}