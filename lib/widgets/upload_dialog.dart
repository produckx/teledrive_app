import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../providers/folders_provider.dart';
import '../services/api_service.dart';
import '../utils/file_icons.dart';

class UploadDialog extends StatefulWidget {
  final int? currentFolderId;

  const UploadDialog({Key? key, this.currentFolderId}) : super(key: key);

  @override
  State<UploadDialog> createState() => _UploadDialogState();
}

class _UploadDialogState extends State<UploadDialog> {
  final List<File> _selectedFiles = [];
  int? _targetFolderId;
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  String? _statusText;

  @override
  void initState() {
    super.initState();
    // Mặc định là null (hiện hint "Chọn thư mục"). Bắt buộc người dùng phải chọn thư mục
    // trước khi tải lên — không dùng Saved Messages làm mặc định nữa.
    _targetFolderId = widget.currentFolderId;
  }

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _selectedFiles.addAll(result.paths.where((p) => p != null).map((p) => File(p!)));
      });
    }
  }

  Future<void> _startUpload() async {
    if (_selectedFiles.isEmpty) return;

    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
    });

    final api = ApiService();
    int successCount = 0;

    for (int i = 0; i < _selectedFiles.length; i++) {
      final file = _selectedFiles[i];
      setState(() {
        _statusText = 'Đang tải lên (${i + 1}/${_selectedFiles.length}): ${file.path.split(Platform.pathSeparator).last}';
      });

      try {
        await api.uploadFile(
          file: file,
          folderId: _targetFolderId,
          onProgress: (sent, total) {
            setState(() {
              _uploadProgress = (i + (sent / total)) / _selectedFiles.length;
            });
          },
        );
        successCount++;
      } catch (e) {
        // Continue with other files
      }
    }

    setState(() {
      _isUploading = false;
      _statusText = 'Hoàn thành! Đã tải lên $successCount/${_selectedFiles.length} file';
    });

    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final folders = context.watch<FoldersProvider>().folders;

    return AlertDialog(
      title: const Text('Tải lên file'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Folder selector — bắt buộc chọn thư mục trước khi tải lên
            DropdownButtonFormField<int?>(
              value: _targetFolderId,
              hint: const Text('Chọn thư mục'),
              decoration: const InputDecoration(
                labelText: 'Thư mục đích',
                border: OutlineInputBorder(),
              ),
              items: folders.map((f) => DropdownMenuItem<int?>(
                value: f.id,
                child: Text(f.name),
              )).toList(),
              onChanged: _isUploading ? null : (val) => setState(() => _targetFolderId = val),
            ),
            const SizedBox(height: 16),

            // Pick files button
            OutlinedButton.icon(
              onPressed: _isUploading ? null : _pickFiles,
              icon: const Icon(Icons.add),
              label: const Text('Chọn file từ thiết bị'),
            ),
            const SizedBox(height: 12),

            // Selected files list
            if (_selectedFiles.isNotEmpty) ...[
              Text(
                'Đã chọn ${_selectedFiles.length} file:',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 150),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _selectedFiles.length,
                  itemBuilder: (context, index) {
                    final file = _selectedFiles[index];
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(FileIcons.fromExtension(file.path.split(Platform.pathSeparator).last.split('.').lastOrNull ?? ''), size: 20),
                      title: Text(
                        file.path.split(Platform.pathSeparator).last,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                      trailing: _isUploading
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close, size: 16),
                              onPressed: () => setState(() => _selectedFiles.removeAt(index)),
                            ),
                    );
                  },
                ),
              ),
            ],

            // Progress bar
            if (_isUploading) ...[
              const SizedBox(height: 16),
              LinearProgressIndicator(value: _uploadProgress),
              const SizedBox(height: 8),
              if (_statusText != null)
                Text(
                  _statusText!,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isUploading ? null : () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          // Phải chọn thư mục + có file mới được tải lên
          onPressed: _isUploading || _selectedFiles.isEmpty || _targetFolderId == null
              ? null
              : _startUpload,
          child: const Text('Tải lên'),
        ),
      ],
    );
  }
}