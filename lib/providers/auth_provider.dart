import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _user;
  bool _isLoading = false;
  String? _error;
  bool _accountLoggedIn = false;
  bool _tgConnected = false;
  String? _authStep; // 'phone', 'code', 'password'

  Map<String, dynamic>? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get authStep => _authStep;
  bool get accountLoggedIn => _accountLoggedIn;
  bool get tgConnected => _tgConnected;
  bool get isSuperuser => _apiService.isSuperuser;
  Map<String, dynamic>? get tgUser => null; // được giữ cho tương lai
  // Đã đăng nhập tài khoản = đủ điều kiện sử dụng app (Telegram dùng session chung)
  bool get isLoggedIn => _apiService.isAuthenticated;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    final status = await _apiService.checkAuthStatus();
    _accountLoggedIn = status['logged_in'] ?? false;
    _tgConnected = status['tg_connected'] ?? false;
    _user = status['user'];
    _isLoading = false;
    notifyListeners();
  }

  // ============ ĐĂNG NHẬP TÀI KHOẢN ============

  Future<bool> accountLogin(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _apiService.accountLogin(email: email, password: password);
      await init();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = _extractError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> accountRegister({
    required String email,
    required String password,
    String? fullName,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _apiService.accountRegister(email: email, password: password, fullName: fullName);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = _extractError(e);
      notifyListeners();
      return false;
    }
  }

  // ============ KẾT NỐI TELEGRAM ============

  Future<bool> sendCode({
    required String phone,
    int? apiId,
    String? apiHash,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _apiService.sendCode(phone: phone, apiId: apiId, apiHash: apiHash);
      _authStep = 'code';
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = _extractError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> signInCode(String code) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await _apiService.signInCode(code);
      if (res['next_step'] == 'password') {
        _authStep = 'password';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      await init();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = _extractError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> checkPassword(String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _apiService.checkPassword(password);
      await init();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = _extractError(e);
      notifyListeners();
      return false;
    }
  }

  // ============ KHÁC ============

  Future<void> logout() async {
    await _apiService.logout();
    _user = null;
    _authStep = null;
    _accountLoggedIn = false;
    _tgConnected = false;
    notifyListeners();
  }

  Future<void> setBaseUrl(String url) async {
    await _apiService.setBaseUrl(url);
    await init();
  }

  void resetAuthStep() {
    _authStep = null;
    _error = null;
    notifyListeners();
  }

  String _extractError(dynamic e) {
    final msg = e.toString();
    if (msg.contains('chưa được kích hoạt')) {
      return 'Tài khoản chưa được kích hoạt. Vui lòng liên hệ quản trị viên.';
    }
    if (msg.contains('Email hoặc mật khẩu')) {
      return 'Email hoặc mật khẩu không đúng';
    }
    return msg;
  }
}