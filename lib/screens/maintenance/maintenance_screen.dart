import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/maintenance_log.dart';
import '../../providers/app_state.dart';
import '../../services/maintenance_service.dart';
import 'add_maintenance_screen.dart';

class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final motorcycle = appState.selectedMotorcycle;

    if (motorcycle == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Maintenance')),
        body: const Center(
          child: Text('Please select a motorcycle first'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance Logs'),
      ),
      body: StreamBuilder<List<MaintenanceLog>>(
        stream: MaintenanceService().getMaintenanceLogs(motorcycle.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.build,
                    size: 80,
                    color: Color(0xFFb1a7a6),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No maintenance logs yet',
                    style: TextStyle(fontSize: 20),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Add your first maintenance log',
                    style: TextStyle(color: Color(0xFFb1a7a6)),
                  ),
                ],
              ),
            );
          }

          final logs = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: logs.length,
            itemBuilder: (context, index) {
              final log = logs[index];
              final isOverdue = log.isOverdue(motorcycle.totalOdometer);
              final isDueSoon = log.isDueSoon(motorcycle.totalOdometer);

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: isOverdue
                    ? const Color(0xFFa4161a).withValues(alpha: 0.2)
                    : isDueSoon
                        ? Colors.orange.withValues(alpha: 0.1)
                        : const Color(0xFF161a1d),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              log.maintenanceType,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (isOverdue)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFa4161a),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'OVERDUE',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )
                          else if (isDueSoon)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.orange,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'DUE SOON',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const Divider(),
                      _buildInfoRow('Date', DateFormat('MMM d, y').format(log.date)),
                      _buildInfoRow(
                        'Odometer',
                        '${NumberFormat('#,##0').format(log.odometer)} km',
                      ),
                      if (log.cost != null)
                        _buildInfoRow('Cost', '₱${NumberFormat('#,##0.00').format(log.cost)}'),
                      if (log.nextDueKm != null)
                        _buildInfoRow(
                          'Next Due (km)',
                          '${NumberFormat('#,##0').format(log.nextDueKm)} km',
                          color: isOverdue ? const Color(0xFFa4161a) : null,
                        ),
                      if (log.nextDueDate != null)
                        _buildInfoRow(
                          'Next Due (date)',
                          DateFormat('MMM d, y').format(log.nextDueDate!),
                        ),
                      if (log.partsReplaced != null)
                        _buildInfoRow('Parts Replaced', log.partsReplaced!),
                      if (log.notes != null && log.notes!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Notes: ${log.notes}',
                            style: const TextStyle(
                              fontStyle: FontStyle.italic,
                              color: Color(0xFFb1a7a6),
                            ),
                          ),
                        ),
                    ],
                  ),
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
            MaterialPageRoute(builder: (_) => const AddMaintenanceScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFFb1a7a6)),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}