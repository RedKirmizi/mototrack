import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/fuel_log.dart';
import '../../providers/app_state.dart';
import '../../services/fuel_service.dart';
import 'add_fuel_log_screen.dart';
import '../../widgets/fuel_efficiency_chart.dart';

class FuelLogScreen extends StatelessWidget {
  const FuelLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final motorcycle = appState.selectedMotorcycle;

    if (motorcycle == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Fuel Logs')),
        body: const Center(
          child: Text('Please select a motorcycle first'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fuel Logs'),
      ),
      body: Column(
        children: [
          FuelEfficiencyChart(motorcycleId: motorcycle.id),
          Expanded(
            child: StreamBuilder<List<FuelLog>>(
              stream: FuelService().getFuelLogs(motorcycle.id),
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
                          Icons.local_gas_station,
                          size: 80,
                          color: Color(0xFFb1a7a6),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No fuel logs yet',
                          style: TextStyle(fontSize: 20),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Add your first fuel log',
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
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  DateFormat('MMM d, y').format(log.date),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '₱${NumberFormat('#,##0.00').format(log.totalCost)}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFa4161a),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(),
                            _buildInfoRow('Odometer', '${NumberFormat('#,##0').format(log.odometer)} km'),
                            _buildInfoRow('Fuel Amount', '${log.fuelAmount.toStringAsFixed(2)} L'),
                            _buildInfoRow('Price/L', '₱${log.pricePerLiter.toStringAsFixed(2)}'),
                            if (log.fuelEfficiency != null)
                              _buildInfoRow(
                                'Efficiency',
                                '${log.fuelEfficiency!.toStringAsFixed(2)} km/L',
                                color: Colors.green,
                              ),
                            if (log.costPerKm != null)
                              _buildInfoRow(
                                'Cost/km',
                                '₱${log.costPerKm!.toStringAsFixed(2)}',
                              ),
                            if (log.gasStationName != null)
                              _buildInfoRow('Station', log.gasStationName!),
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
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddFuelLogScreen()),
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