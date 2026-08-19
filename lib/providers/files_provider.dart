import 'package:flutter/material.dart';
import '../models/file_model.dart';
import '../services/api_service.dart';

class FilesProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  // Toàn bộ file tải về từ server (không lọc)
  List<FileModel> _allFiles = [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;
  int? _selectedFolderId;
  String _search = '';

  // Danh sách file đã lọc theo folder + search (tính phía client, không gọi API)
  List<FileModel> get files {
    var result = _allFiles;
    if (_selectedFolderId != null) {
      result = result.where((f) => f.folderId == _selectedFolderId).toList();
    }
    if (_search.trim().isNotEmpty) {
      final q = _search.trim().toLowerCase();
      result = result.where((f) => f.name.toLowerCase().contains(q)).toList();
    }
    return result;
  }

  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;
  int get total => _allFiles.length;
  int? get selectedFolderId => _selectedFolderId;

  // Luôn false vì đã tải toàn bộ file một lần
  bool get hasMore => false;

  Future<void> loadFiles({bool refresh = false}) async {
    if (_isLoading) return;
    // Nếu đã tải rồi và không phải refresh thì bỏ qua (chuyển tab không tải lại)
    if (_hasLoaded && !refresh) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Tải TẤT CẢ file một lần (folder_id=null => server trả toàn bộ)
      _allFiles = await _apiService.listFiles(limit: 100000);
      _hasLoaded = true;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => loadFiles(refresh: true);

  // Chỉ cập nhật bộ lọc phía client — KHÔNG gọi API
  void setFolder(int? folderId) {
    _selectedFolderId = folderId;
    notifyListeners();
  }

  // Chỉ cập nhật bộ lọc phía client — KHÔNG gọi API
  void setSearch(String query) {
    _search = query;
    notifyListeners();
  }

  Future<bool> deleteFile(FileModel file) async {
    try {
      await _apiService.deleteFile(file.messageId, folderId: file.folderId);
      _allFiles.removeWhere((f) => f.messageId == file.messageId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> renameFile(FileModel file, String newName) async {
    try {
      await _apiService.renameFile(file.messageId, name: newName, folderId: file.folderId);
      final index = _allFiles.indexWhere((f) => f.messageId == file.messageId);
      if (index != -1) {
        final old = _allFiles[index];
        _allFiles[index] = FileModel(
          id: old.id,
          messageId: old.messageId,
          folderId: old.folderId,
          name: newName,
          size: old.size,
          mimeType: old.mimeType,
          fileExt: old.fileExt,
          createdAt: old.createdAt,
          encryptionState: old.encryptionState,
          isFavorite: old.isFavorite,
          isPinned: old.isPinned,
          folderName: old.folderName,
          canManage: old.canManage,
          ownerUserId: old.ownerUserId,
          uploadedByUserId: old.uploadedByUserId,
        );
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<List<FileModel>> search(String query) async {
    return _apiService.searchFiles(query, folderId: _selectedFolderId);
  }
}
