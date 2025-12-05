import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/fuel_log.dart';
import '../../providers/app_state.dart';
import '../../services/auth_service.dart';
import '../../services/fuel_service.dart';
import '../../services/motorcycle_service.dart';

class AddFuelLogScreen extends StatefulWidget {
  const AddFuelLogScreen({super.key});

  @override
  State<AddFuelLogScreen> createState() => _AddFuelLogScreenState();
}

class _AddFuelLogScreenState extends State<AddFuelLogScreen> {
  final _formKey = GlobalKey<FormState>();

  final _odometerController = TextEditingController();
  final _amountPaidController = TextEditingController();      // NEW
  final _pricePerLiterController = TextEditingController();
  final _fuelAmountController = TextEditingController();      // AUTO-CALCULATED
  final _gasStationController = TextEditingController();
  final _notesController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadLastOdometer();

    // Add listeners to auto-calc fuel amount
    _amountPaidController.addListener(_calculateFuelAmount);
    _pricePerLiterController.addListener(_calculateFuelAmount);
  }

  void _calculateFuelAmount() {
    final paid = double.tryParse(_amountPaidController.text);
    final price = double.tryParse(_pricePerLiterController.text);

    if (paid != null && price != null && price > 0) {
      final liters = paid / price;
      _fuelAmountController.text = liters.toStringAsFixed(3);
    } else {
      _fuelAmountController.text = "";
    }

    setState(() {});
  }

  Future<void> _loadLastOdometer() async {
    final appState = Provider.of<AppState>(context, listen: false);
    final mc = appState.selectedMotorcycle;

    if (mc != null) {
      _odometerController.text = mc.totalOdometer.toStringAsFixed(0);
    }
  }

  Future<void> _saveFuelLog() async {
    if (!_formKey.currentState!.validate()) return;

    final appState = Provider.of<AppState>(context, listen: false);
    final mc = appState.selectedMotorcycle;

    if (mc == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a motorcycle first')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final odometer = double.parse(_odometerController.text);
      final amountPaid = double.parse(_amountPaidController.text);
      final pricePerLiter = double.parse(_pricePerLiterController.text);
      final fuelAmount = double.parse(_fuelAmountController.text);

      final totalCost = amountPaid; // Total paid IS the total cost

      // Get last fuel log for efficiency
      final lastLog = await FuelService().getLastFuelLog(mc.id);
      double? fuelEfficiency;
      double? costPerKm;

      if (lastLog != null && lastLog.odometer < odometer) {
        final distance = odometer - lastLog.odometer;
        fuelEfficiency = distance / fuelAmount;
        costPerKm = totalCost / distance;
      }

      final log = FuelLog(
        id: '',
        motorcycleId: mc.id,
        userId: AuthService().currentUser?.uid ?? '',
        odometer: odometer,
        fuelAmount: fuelAmount,
        pricePerLiter: pricePerLiter,
        totalCost: totalCost,
        gasStationName: _gasStationController.text.trim().isEmpty
            ? null
            : _gasStationController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        date: DateTime.now(),
        fuelEfficiency: fuelEfficiency,
        costPerKm: costPerKm,
      );

      await FuelService().addFuelLog(log);

      // Update odometer
      await MotorcycleService().updateOdometer(mc.id, odometer);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fuel log added successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _quickAddKm(double km) {
    final current = double.tryParse(_odometerController.text) ?? 0;
    _odometerController.text = (current + km).toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Fuel Log'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ----------------- ODOMETER -----------------
              TextFormField(
                controller: _odometerController,
                decoration: const InputDecoration(
                  labelText: 'Odometer (km)',
                  hintText: 'Current reading',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter odometer reading';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),

              Wrap(
                spacing: 8,
                children: [
                  ActionChip(label: const Text('+10 km'), onPressed: () => _quickAddKm(10)),
                  ActionChip(label: const Text('+50 km'), onPressed: () => _quickAddKm(50)),
                  ActionChip(label: const Text('+100 km'), onPressed: () => _quickAddKm(100)),
                ],
              ),

              const SizedBox(height: 16),

              // ----------------- AMOUNT PAID -----------------
              TextFormField(
                controller: _amountPaidController,
                decoration: const InputDecoration(
                  labelText: 'Amount Paid (₱)',
                  hintText: 'e.g., 300',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Enter amount paid';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Enter a valid number';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // ----------------- PRICE PER LITER -----------------
              TextFormField(
                controller: _pricePerLiterController,
                decoration: const InputDecoration(
                  labelText: 'Price per Liter (₱)',
                  hintText: 'e.g., 65.50',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Enter price per liter';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Enter a valid number';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // ----------------- AUTO-FUEL AMOUNT -----------------
              TextFormField(
                controller: _fuelAmountController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Fuel Amount (L)',
                  hintText: 'Auto-calculated',
                ),
              ),

              const SizedBox(height: 16),

              // ----------------- OPTIONAL FIELDS -----------------
              TextFormField(
                controller: _gasStationController,
                decoration: const InputDecoration(
                  labelText: 'Gas Station (optional)',
                ),
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                ),
                maxLines: 3,
              ),

              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: _isLoading ? null : _saveFuelLog,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save Fuel Log'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _odometerController.dispose();
    _amountPaidController.dispose();
    _pricePerLiterController.dispose();
    _fuelAmountController.dispose();
    _gasStationController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
