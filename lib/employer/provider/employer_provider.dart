import 'package:flutter/material.dart';
import 'package:work_by_hour/services/api_service.dart';
import 'package:work_by_hour/employer/data/employer_overview.dart';

class EmployerProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  EmployerOverview? _overview;
  bool _isLoading = false;
  String? _error;

  EmployerOverview? get overview => _overview;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchDashboardData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _overview = await _apiService.getEmployerOverview();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
