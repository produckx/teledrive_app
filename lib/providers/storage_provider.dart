import 'package:flutter/material.dart';
import '../models/storage_model.dart';
import '../services/api_service.dart';

class StorageProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  StorageStats? _stats;
  List<Map<String, dynamic>> _duplicates = [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;

  StorageStats? get stats => _stats;
  List<Map<String, dynamic>> get duplicates => _duplicates;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;

  Future<void> loadStorageData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _stats = await _apiService.getStorageStats();
      _duplicates = await _apiService.getDuplicates();
      _hasLoaded = true;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}