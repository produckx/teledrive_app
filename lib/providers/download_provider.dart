import 'package:flutter/material.dart';
import '../models/file_model.dart';

class DownloadModel {
  final int messageId;
  final String name;
  final double progress;
  final bool isComplete;

  DownloadModel({
    required this.messageId,
    required this.name,
    this.progress = 0.0,
    this.isComplete = false,
  });

  DownloadModel copyWith({
    double? progress,
    bool? isComplete,
  }) {
    return DownloadModel(
      messageId: messageId,
      name: name,
      progress: progress ?? this.progress,
      isComplete: isComplete ?? this.isComplete,
    );
  }
}

class DownloadProvider extends ChangeNotifier {
  final List<DownloadModel> _activeDownloads = [];

  List<DownloadModel> get activeDownloads => List.unmodifiable(_activeDownloads);

  bool get hasActiveDownload => _activeDownloads.isNotEmpty;

  void startDownload(FileModel file) {
    final index = _activeDownloads.indexWhere((d) => d.messageId == file.messageId);
    if (index == -1) {
      _activeDownloads.add(DownloadModel(messageId: file.messageId, name: file.name));
      notifyListeners();
    }
  }

  void updateProgress(int messageId, double progress) {
    final index = _activeDownloads.indexWhere((d) => d.messageId == messageId);
    if (index != -1) {
      _activeDownloads[index] = _activeDownloads[index].copyWith(progress: progress);
      notifyListeners();
    }
  }

  void completeDownload(int messageId) {
    final index = _activeDownloads.indexWhere((d) => d.messageId == messageId);
    if (index != -1) {
      _activeDownloads.removeAt(index);
      notifyListeners();
    }
  }

  void cancelDownload(int messageId) {
    final index = _activeDownloads.indexWhere((d) => d.messageId == messageId);
    if (index != -1) {
      _activeDownloads.removeAt(index);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _activeDownloads.clear();
    super.dispose();
  }
}