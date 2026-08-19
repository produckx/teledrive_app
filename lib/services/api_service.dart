import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/file_model.dart';
import '../models/folder_model.dart';
import '../models/storage_model.dart';
import '../utils/constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal() {
    _setupDio();
  }

  late Dio _dio;
  String _baseUrl = AppConstants.defaultBaseUrl;
  String? _accountToken;
  bool _isAuthorized = false;
  bool _isSuperuser = false;

  String get baseUrl => _baseUrl;
  bool get isAuthenticated => _isAuthorized;
  bool get isSuperuser => _isSuperuser;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _baseUrl = prefs.getString(AppConstants.keyBaseUrl) ?? AppConstants.defaultBaseUrl;
    _accountToken = prefs.getString(AppConstants.keyAuthToken);
    _setupDio();
    await checkAuthStatus();
  }

  void _setupDio() {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
      headers: {
        'Content-Type': 'application/json',
        if (_accountToken != null) 'Authorization': 'Bearer $_accountToken',
      },
    ));
  }

  Future<void> setAccountToken(String token) async {
    _accountToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyAuthToken, token);
    _setupDio();
  }

  Future<void> clearAccountToken() async {
    _accountToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyAuthToken);
    _setupDio();
  }

  Future<void> setBaseUrl(String url) async {
    _baseUrl = url;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyBaseUrl, url);
    _setupDio();
  }

  // ==================== ACCOUNT + TELEGRAM AUTH ====================

  Future<Map<String, dynamic>> checkAuthStatus() async {
    try {
      final response = await _dio.get('/api/auth/status');
      // Chỉ cần đăng nhập tài khoản; Telegram dùng session dùng chung (admin)
      _isAuthorized = response.data['logged_in'] ?? false;
      final user = response.data['user'];
      _isSuperuser = (user is Map && user['is_superuser'] == true);
      return response.data;
    } catch (e) {
      _isAuthorized = false;
      _isSuperuser = false;
      return {'logged_in': false, 'tg_connected': false};
    }
  }

  Future<Map<String, dynamic>> accountLogin({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post('/api/auth/login', data: {
      'email': email,
      'password': password,
    });
    final token = response.data['access_token'] as String?;
    if (token != null) {
      await setAccountToken(token);
    }
    return response.data;
  }

  Future<Map<String, dynamic>> accountRegister({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final response = await _dio.post('/api/auth/register', data: {
      'email': email,
      'password': password,
      if (fullName != null) 'full_name': fullName,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> sendCode({
    required String phone,
    int? apiId,
    String? apiHash,
  }) async {
    final response = await _dio.post('/api/auth/send-code', data: {
      'phone': phone,
      if (apiId != null) 'api_id': apiId,
      if (apiHash != null) 'api_hash': apiHash,
    });
    return response.data['data'];
  }

  Future<Map<String, dynamic>> signInCode(String code) async {
    final response = await _dio.post('/api/auth/sign-in', data: {
      'code': code,
    });
    final data = response.data['data'];
    if (data['success'] == true) {
      _isAuthorized = true;
    }
    return data;
  }

  Future<Map<String, dynamic>> checkPassword(String password) async {
    final response = await _dio.post('/api/auth/check-password', data: {
      'password': password,
    });
    final data = response.data['data'];
    if (data['success'] == true) {
      _isAuthorized = true;
    }
    return data;
  }

  Future<String> startQrLogin({int? apiId, String? apiHash}) async {
    final response = await _dio.post('/api/auth/qr/start', data: {
      if (apiId != null) 'api_id': apiId,
      if (apiHash != null) 'api_hash': apiHash,
    });
    return response.data['data']['url'];
  }

  Future<Map<String, dynamic>> pollQrLogin() async {
    final response = await _dio.get('/api/auth/qr/poll');
    final data = response.data['data'];
    if (data['success'] == true) {
      _isAuthorized = true;
    }
    return data;
  }

  Future<void> logout() async {
    try {
      await _dio.post('/api/auth/logout');
    } catch (_) {}
    await clearAccountToken();
    _isAuthorized = false;
  }

  // ==================== FILES ====================

  Future<List<FileModel>> listFiles({
    int? folderId,
    String? search,
    int limit = 100,
    int offset = 0,
  }) async {
    final response = await _dio.get('/api/files', queryParameters: {
      if (folderId != null) 'folder_id': folderId,
      if (search != null && search.isNotEmpty) 'search': search,
      'limit': limit,
      'offset': offset,
    });
    final data = response.data['data'] as List;
    return data.map((e) => FileModel.fromJson(e)).toList();
  }

  Future<List<FileModel>> searchFiles(String query, {int? folderId, int limit = 50}) async {
    return listFiles(folderId: folderId, search: query, limit: limit);
  }

  Future<FileModel> getFile(int messageId, {int? folderId}) async {
    final response = await _dio.get('/api/files/$messageId', queryParameters: {
      if (folderId != null) 'folder_id': folderId,
    });
    return FileModel.fromJson(response.data);
  }

  Future<FileModel> uploadFile({
    required File file,
    int? folderId,
    void Function(int, int)? onProgress,
  }) async {
    final fileName = file.path.split(Platform.pathSeparator).last;
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: fileName),
      if (folderId != null) 'folder_id': folderId,
    });

    final response = await _dio.post(
      '/api/files',
      data: formData,
      onSendProgress: (sent, total) {
        if (onProgress != null) onProgress(sent, total);
      },
    );
    return FileModel.fromJson(response.data['data']);
  }

  Future<void> deleteFile(int messageId, {int? folderId}) async {
    await _dio.delete('/api/files/$messageId', queryParameters: {
      if (folderId != null) 'folder_id': folderId,
    });
  }

  Future<void> renameFile(int messageId, {required String name, int? folderId}) async {
    await _dio.patch('/api/files/$messageId', data: {
      'name': name,
      if (folderId != null) 'folder_id': folderId,
    });
  }

  Future<void> moveFile(int messageId, {
    required int? targetFolderId,
    int? sourceFolderId,
  }) async {
    await _dio.post('/api/files/$messageId/move', data: {
      'target_folder_id': targetFolderId,
      if (sourceFolderId != null) 'source_folder_id': sourceFolderId,
    });
  }

  String getDownloadUrl(int messageId, {int? folderId}) {
    final params = folderId != null ? '?folder_id=$folderId' : '';
    return '$_baseUrl/api/files/$messageId/download$params';
  }

  // ==================== FOLDERS ====================

  Future<List<FolderModel>> listFolders() async {
    final response = await _dio.get('/api/folders');
    final data = response.data['data'] as List;
    return data.map((e) => FolderModel.fromJson(e)).toList();
  }

  Future<FolderModel> createFolder({
    required String name,
    bool isPublic = false,
    String? username,
  }) async {
    final response = await _dio.post('/api/folders', data: {
      'name': name,
      'is_public': isPublic,
      if (username != null) 'username': username,
    });
    return FolderModel.fromJson(response.data['data']);
  }

  Future<void> renameFolder(int folderId, {required String name}) async {
    await _dio.patch('/api/folders/$folderId', data: {
      'name': name,
    });
  }

  Future<void> toggleFolderVisibility(int folderId, {required bool isPublic}) async {
    await _dio.post('/api/folders/$folderId/visibility', data: {
      'is_public': isPublic,
    });
  }

  Future<void> deleteFolder(int folderId) async {
    await _dio.delete('/api/folders/$folderId');
  }

  // ==================== STORAGE ====================

  Future<StorageStats> getStorageStats() async {
    final response = await _dio.get('/api/storage/stats');
    return StorageStats.fromJson(response.data);
  }

  Future<List<Map<String, dynamic>>> getDuplicates() async {
    final response = await _dio.get('/api/storage/duplicates');
    final data = response.data as List;
    return data.map((e) => Map<String, dynamic>.from(e)).toList();
  }
}