import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/maintenance_log.dart';
import '../../providers/app_state.dart';
import '../../services/auth_service.dart';
import '../../services/maintenance_service.dart';
import '../../services/motorcycle_service.dart';
import 'package:intl/intl.dart';


class AddMaintenanceScreen extends StatefulWidget {
  const AddMaintenanceScreen({super.key});

  @override
  State<AddMaintenanceScreen> createState() => _AddMaintenanceScreenState();
}

class _AddMaintenanceScreenState extends State<AddMaintenanceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _odometerController = TextEditingController();
  final _costController = TextEditingController();
  final _notesController = TextEditingController();
  final _partsController = TextEditingController();
  final _nextDueKmController = TextEditingController();
  
  String _maintenanceType = 'Oil Change';
  bool _isLoading = false;
  DateTime? _nextDueDate;

  final List<String> _maintenanceTypes = [
    'Oil Change',
    'Chain Cleaning',
    'Chain Replacement',
    'Tire Replacement',
    'Brake Pad Replacement',
    'Battery Replacement',
    'Spark Plug',
    'Air Filter',
    'Coolant',
    'Custom',
  ];

  @override
  void initState() {
    super.initState();
    _loadLastOdometer();
  }

  Future<void> _loadLastOdometer() async {
    final appState = Provider.of<AppState>(context, listen: false);
    final motorcycle = appState.selectedMotorcycle;
    if (motorcycle != null) {
      _odometerController.text = motorcycle.totalOdometer.toStringAsFixed(0);
    }
  }

  Future<void> _saveMaintenanceLog() async {
    if (!_formKey.currentState!.validate()) return;

    final appState = Provider.of<AppState>(context, listen: false);
    final motorcycle = appState.selectedMotorcycle;

    if (motorcycle == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a motorcycle first')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final odometer = double.parse(_odometerController.text);
      final cost = _costController.text.isEmpty
          ? null
          : double.parse(_costController.text);
      final nextDueKm = _nextDueKmController.text.isEmpty
          ? null
          : double.parse(_nextDueKmController.text);

      final maintenanceLog = MaintenanceLog(
        id: '',
        motorcycleId: motorcycle.id,
        userId: AuthService().currentUser?.uid ?? '',
        maintenanceType: _maintenanceType,
        odometer: odometer,
        cost: cost,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        partsReplaced: _partsController.text.trim().isEmpty
            ? null
            : _partsController.text.trim(),
        date: DateTime.now(),
        nextDueKm: nextDueKm,
        nextDueDate: _nextDueDate,
      );

      await MaintenanceService().addMaintenanceLog(maintenanceLog);

      // Update motorcycle odometer if newer
      if (odometer > motorcycle.totalOdometer) {
        await MotorcycleService().updateOdometer(motorcycle.id, odometer);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Maintenance log added successfully')),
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

  // Future<void> _selectNextDueDate() async {
  //   final date = await showDatePicker(
  //     context: context,
  //     initialDate: DateTime.now().add(const Duration(days: 180)),
  //     firstDate: DateTime.now(),
  //     lastDate: DateTime.now().add(const Duration(days: 3650)),
  //   );
  //   if (date != null) {
  //     setState(() => _nextDueDate = date);
  //   }
  // }

  Future<void> _selectNextDueDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _nextDueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    
    if (date != null) {
      setState(() => _nextDueDate = date);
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
        title: const Text('Add Maintenance'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _maintenanceType,
                decoration: const InputDecoration(
                  labelText: 'Maintenance Type',
                ),
                items: _maintenanceTypes.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _maintenanceType = value);
                  }
                },
              ),

              const SizedBox(height: 16),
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
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    label: const Text('+10 km'),
                    onPressed: () => _quickAddKm(10),
                  ),
                  ActionChip(
                    label: const Text('+50 km'),
                    onPressed: () => _quickAddKm(50),
                  ),
                  ActionChip(
                    label: const Text('+100 km'),
                    onPressed: () => _quickAddKm(100),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _costController,
                decoration: const InputDecoration(
                  labelText: 'Cost (₱) - Optional',
                  hintText: 'e.g., 1500',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _partsController,
                decoration: const InputDecoration(
                  labelText: 'Parts Replaced - Optional',
                  hintText: 'e.g., 10W-40 synthetic oil',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes - Optional',
                  hintText: 'Any additional notes',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              const Text(
                'Next Service Due',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFb1a7a6),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nextDueKmController,
                decoration: const InputDecoration(
                  labelText: 'Next Due Odometer (km) - Optional',
                  hintText: 'e.g., 8000',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _selectNextDueDate,
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  _nextDueDate == null
                      ? 'Select Next Due Date (Optional)'
                      : 'Next Due: ${DateFormat('MMM d, y').format(_nextDueDate!)}',
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveMaintenanceLog,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save Maintenance Log'),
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
    _costController.dispose();
    _notesController.dispose();
    _partsController.dispose();
    _nextDueKmController.dispose();
    super.dispose();
  }
}
