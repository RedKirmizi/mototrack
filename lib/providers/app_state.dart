import 'package:flutter/material.dart';
import '../models/motorcycle.dart';

class AppState extends ChangeNotifier {
  Motorcycle? _selectedMotorcycle;

  Motorcycle? get selectedMotorcycle => _selectedMotorcycle;

  void selectMotorcycle(Motorcycle motorcycle) {
    _selectedMotorcycle = motorcycle;
    notifyListeners();
  }

  void clearSelection() {
    _selectedMotorcycle = null;
    notifyListeners();
  }
}