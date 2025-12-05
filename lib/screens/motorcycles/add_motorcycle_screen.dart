import 'package:flutter/material.dart';
import '../../models/motorcycle.dart';
import '../../services/auth_service.dart';
import '../../services/motorcycle_service.dart';

class AddMotorcycleScreen extends StatefulWidget {
  final Motorcycle? motorcycle; // null = add, non-null = edit
  const AddMotorcycleScreen({super.key, this.motorcycle});

  @override
  State<AddMotorcycleScreen> createState() => _AddMotorcycleScreenState();
}

class _AddMotorcycleScreenState extends State<AddMotorcycleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();
  final _displacementController = TextEditingController();
  final _odometerController = TextEditingController();
  String _fuelType = 'Gasoline';
  bool _isLoading = false;

  final List<String> _fuelTypes = ['Gasoline', 'Diesel', 'Electric'];

  @override
  void initState() {
    super.initState();
    if (widget.motorcycle != null) {
      _modelController.text = widget.motorcycle!.model;
      _yearController.text = widget.motorcycle!.year.toString();
      _displacementController.text = widget.motorcycle!.engineDisplacement;
      _odometerController.text = widget.motorcycle!.totalOdometer.toString();
      _fuelType = widget.motorcycle!.fuelType;
    }
  }

  Future<void> _saveMotorcycle() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final motorcycle = Motorcycle(
        id: widget.motorcycle?.id ?? '',
        userId: AuthService().currentUser?.uid ?? '',
        model: _modelController.text.trim(),
        year: int.parse(_yearController.text),
        engineDisplacement: _displacementController.text.trim(),
        fuelType: _fuelType,
        totalOdometer: double.parse(_odometerController.text),
        createdAt: widget.motorcycle?.createdAt ?? DateTime.now(),
      );

      if (widget.motorcycle != null) {
        // Update Firestore with a Map
        await MotorcycleService().updateMotorcycle(motorcycle.id, motorcycle.toMap());
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Motorcycle updated successfully')),
          );
        }
      } else {
        await MotorcycleService().addMotorcycle(motorcycle);
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Motorcycle added successfully')),
          );
        }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.motorcycle != null ? 'Edit Motorcycle' : 'Add Motorcycle'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _modelController,
                decoration: const InputDecoration(labelText: 'Model', hintText: 'e.g., Honda CBR150R'),
                validator: (value) => (value == null || value.isEmpty) ? 'Please enter motorcycle model' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _yearController,
                decoration: const InputDecoration(labelText: 'Year', hintText: 'e.g., 2020'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter year';
                  final year = int.tryParse(value);
                  if (year == null || year < 1900 || year > DateTime.now().year + 1) {
                    return 'Please enter a valid year';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _displacementController,
                decoration: const InputDecoration(labelText: 'Engine Displacement', hintText: 'e.g., 150cc'),
                validator: (value) => (value == null || value.isEmpty) ? 'Please enter engine displacement' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _fuelType,
                decoration: const InputDecoration(labelText: 'Fuel Type'),
                items: _fuelTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _fuelType = value);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _odometerController,
                decoration: const InputDecoration(labelText: 'Current Odometer (km)', hintText: 'e.g., 5000'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter current odometer reading';
                  if (double.tryParse(value) == null) return 'Please enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveMotorcycle,
                child: _isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(widget.motorcycle != null ? 'Update Motorcycle' : 'Add Motorcycle'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _modelController.dispose();
    _yearController.dispose();
    _displacementController.dispose();
    _odometerController.dispose();
    super.dispose();
  }
}
