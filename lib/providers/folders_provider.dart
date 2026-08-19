import 'package:flutter/material.dart';
import '../models/folder_model.dart';
import '../services/api_service.dart';

class FoldersProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<FolderModel> _folders = [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;

  List<FolderModel> get folders => _folders;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;

  void setFolderId(int? folderId) {
    _selectedFolderId = folderId;
    notifyListeners();
  }

  int? get selectedFolderId => _selectedFolderId;
  int? _selectedFolderId;

  Future<void> loadFolders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _folders = await _apiService.listFolders();
      _hasLoaded = true;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createFolder({
    required String name,
    int? parentId,
    String? username,
    bool isPublic = false,
  }) async {
    try {
      final folder = await _apiService.createFolder(
        name: name,
        isPublic: isPublic,
        username: username,
      );
      _folders.add(folder);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> renameFolder(int folderId, String newName) async {
    try {
      await _apiService.renameFolder(folderId, name: newName);
      final index = _folders.indexWhere((f) => f.id == folderId);
      if (index != -1) {
        _folders[index] = FolderModel(
          id: folderId,
          name: newName,
          username: _folders[index].username,
          isPublic: _folders[index].isPublic,
          displayOrder: _folders[index].displayOrder,
          createdAt: _folders[index].createdAt,
          fileCount: _folders[index].fileCount,
          isOwner: _folders[index].isOwner,
          ownerUserId: _folders[index].ownerUserId,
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

  Future<bool> deleteFolder(int folderId) async {
    try {
      await _apiService.deleteFolder(folderId);
      _folders.removeWhere((f) => f.id == folderId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleVisibility(int folderId, {required bool isPublic}) async {
    try {
      await _apiService.toggleFolderVisibility(folderId, isPublic: isPublic);
      final index = _folders.indexWhere((f) => f.id == folderId);
      if (index != -1) {
        _folders[index] = FolderModel(
          id: _folders[index].id,
          name: _folders[index].name,
          username: _folders[index].username,
          isPublic: isPublic,
          displayOrder: _folders[index].displayOrder,
          createdAt: _folders[index].createdAt,
          fileCount: _folders[index].fileCount,
          isOwner: _folders[index].isOwner,
          ownerUserId: _folders[index].ownerUserId,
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
}