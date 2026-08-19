import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/file_model.dart';
import '../providers/files_provider.dart';
import '../providers/folders_provider.dart';
import '../providers/download_provider.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';
import '../utils/file_icons.dart';
import '../utils/formatters.dart';
import '../widgets/file_card.dart';

class FilesScreen extends StatefulWidget {
  const FilesScreen({Key? key}) : super(key: key);

  @override
  State<FilesScreen> createState() => _FilesScreenState();
}

class _FilesScreenState extends State<FilesScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isGridView = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final filesProvider = context.read<FilesProvider>();
      final foldersProvider = context.read<FoldersProvider>();
      if (!filesProvider.hasLoaded) filesProvider.loadFiles(refresh: true);
      if (!foldersProvider.hasLoaded) foldersProvider.loadFolders();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _downloadFile(FileModel file) {
    final downloadProvider = context.read<DownloadProvider>();
    downloadProvider.startDownload(file);
    _performDownload(file, downloadProvider);
  }

  void _performDownload(FileModel file, DownloadProvider downloadProvider) async {
    final url = ApiService().getDownloadUrl(file.messageId, folderId: file.folderId);
    final dio = Dio();

    Directory? downloadDir;
    if (Theme.of(context).platform == TargetPlatform.android) {
      downloadDir = await getExternalStorageDirectory();
    } else if (Theme.of(context).platform == TargetPlatform.iOS) {
      downloadDir = await getApplicationDocumentsDirectory();
    } else {
      downloadDir = await getExternalStorageDirectory() ?? await getApplicationDocumentsDirectory();
    }

    if (downloadDir == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể xác định thư mục tải xuống')),
        );
      }
      downloadProvider.cancelDownload(file.messageId);
      return;
    }

    final savePath = '${downloadDir.path}${Platform.pathSeparator}${file.name}';
    final headers = await _getAuthHeaders();

    try {
      await dio.download(
        url,
        savePath,
        options: Options(headers: headers),
        onReceiveProgress: (received, total) {
          if (total > 0 && mounted) {
            downloadProvider.updateProgress(file.messageId, received / total);
          }
        },
      );

      if (mounted) {
        downloadProvider.completeDownload(file.messageId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đã tải xuống: ${file.name}')),
        );
      }
    } on DioException catch (e) {
      final fileObj = File(savePath);
      if (fileObj.existsSync()) {
        fileObj.deleteSync();
      }
      downloadProvider.cancelDownload(file.messageId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi tải xuống: ${e.message ?? e}')),
        );
      }
    } catch (e) {
      downloadProvider.cancelDownload(file.messageId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi tải xuống: $e')),
        );
      }
    }
  }

  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.keyAuthToken);
    return {
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  @override
  Widget build(BuildContext context) {
    final filesProvider = context.watch<FilesProvider>();
    final foldersProvider = context.watch<FoldersProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Tìm kiếm file...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  filesProvider.setSearch('');
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        isDense: true,
                      ),
                      onChanged: (value) => filesProvider.setSearch(value),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    onPressed: () => setState(() => _isGridView = !_isGridView),
                    icon: Icon(_isGridView ? Icons.view_list : Icons.grid_view),
                    tooltip: _isGridView ? 'Chế độ danh sách' : 'Chế độ lưới',
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: () => filesProvider.refresh(),
                    icon: const Icon(Icons.refresh),
                    tooltip: 'Làm mới',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _FolderFilterChip(
                      label: 'Tất cả',
                      isSelected: filesProvider.selectedFolderId == null,
                      onTap: () => filesProvider.setFolder(null),
                    ),
                    ...foldersProvider.folders.map((folder) => _FolderFilterChip(
                      label: folder.name,
                      isSelected: filesProvider.selectedFolderId == folder.id,
                      onTap: () => filesProvider.setFolder(folder.id),
                    )),
                  ],
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: filesProvider.isLoading && filesProvider.files.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : filesProvider.error != null && filesProvider.files.isEmpty
                  ? _ErrorView(
                      error: filesProvider.error!,
                      onRetry: () => filesProvider.loadFiles(refresh: true),
                    )
                  : filesProvider.files.isEmpty
                      ? const Center(
                          child: Text('Không có file nào', style: TextStyle(color: Colors.grey)),
                        )
                      : _isGridView
                          ? _FileGridView(
                              files: filesProvider.files,
                              onTap: (file) => _showFileDetail(file),
                              onDelete: (file) => _deleteFile(file),
                              onDownload: (file) => _downloadFile(file),
                            )
                          : ListView.builder(
                              itemCount: filesProvider.files.length + (filesProvider.hasMore ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index >= filesProvider.files.length) {
                                  if (filesProvider.hasMore) {
                                    filesProvider.loadFiles();
                                  }
                                  return const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(16),
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                }
                                final file = filesProvider.files[index];
                                return FileCard(
                                  file: file,
                                  onTap: () => _showFileDetail(file),
                                  onDelete: () => _deleteFile(file),
                                  onDownload: () => _downloadFile(file),
                                );
                              },
                            ),
        ),
      ],
    );
  }

  void _showFileDetail(FileModel file) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(file.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DetailRow(label: 'Kích thước', value: Formatters.formatBytes(file.size)),
            _DetailRow(label: 'Loại', value: file.mimeType ?? 'Unknown'),
            _DetailRow(label: 'Thư mục', value: file.folderName ?? 'Saved Messages'),
            _DetailRow(label: 'Ngày tải lên', value: Formatters.formatDateTime(file.createdAt)),
            _DetailRow(label: 'ID', value: file.messageId.toString()),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Đóng')),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _downloadFile(file);
            },
            icon: const Icon(Icons.download, size: 18),
            label: const Text('Tải xuống'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteFile(FileModel file) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa file?'),
        content: Text('Bạn có chắc muốn xóa "${file.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (!mounted) return;
      final success = await context.read<FilesProvider>().deleteFile(file);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã xóa file')),
        );
      }
    }
  }
}

class _FolderFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FolderFilterChip({
    Key? key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorView({Key? key, required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 16),
          const Text('Không thể tải file'),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }
}

class _FileGridView extends StatelessWidget {
  final List<FileModel> files;
  final void Function(FileModel) onTap;
  final void Function(FileModel) onDelete;
  final void Function(FileModel) onDownload;

  const _FileGridView({
    Key? key,
    required this.files,
    required this.onTap,
    required this.onDelete,
    required this.onDownload,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        childAspectRatio: 0.9,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: files.length,
      itemBuilder: (context, index) {
        final file = files[index];
        return Card(
          clipBehavior: Clip.hardEdge,
          child: Stack(
            children: [
              InkWell(
                onTap: () => onTap(file),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        FileIcons.fromMimeType(file.mimeType),
                        size: 40,
                        color: FileIcons.colorFromMimeType(file.mimeType),
                      ),
                      const Spacer(),
                      Text(
                        file.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        Formatters.formatBytes(file.size),
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, size: 20, color: Colors.grey.shade600),
                  onSelected: (value) {
                    if (value == 'download') onDownload(file);
                    if (value == 'delete') onDelete(file);
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'download',
                      child: Row(children: [Icon(Icons.download, size: 20), SizedBox(width: 8), Text('Tải xuống')]),
                    ),
                    const PopupMenuDivider(),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(children: [Icon(Icons.delete_outline, color: Colors.red, size: 20), SizedBox(width: 8), Text('Xóa', style: TextStyle(color: Colors.red))]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({Key? key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}