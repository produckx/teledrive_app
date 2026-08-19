import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/storage_provider.dart';
import '../utils/formatters.dart';

class StorageScreen extends StatefulWidget {
  const StorageScreen({Key? key}) : super(key: key);

  @override
  State<StorageScreen> createState() => _StorageScreenState();
}

class _StorageScreenState extends State<StorageScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Chỉ tải khi chưa có dữ liệu — không tự tải lại khi chuyển tab
      if (!context.read<StorageProvider>().hasLoaded) {
        context.read<StorageProvider>().loadStorageData();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final storage = context.watch<StorageProvider>();
    final stats = storage.stats;

    return RefreshIndicator(
      onRefresh: () => storage.loadStorageData(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Total storage summary
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tổng quan lưu trữ',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Dung lượng đã dùng:'),
                      Text(
                        stats != null ? Formatters.formatBytes(stats.totalStorageUsedBytes) : '-',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Tổng số file:'),
                      Text(
                        stats?.totalFileCount.toString() ?? '-',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // MIME Types breakdown
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Phân bố loại file',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (stats == null || stats.mimeTypes.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: Text('Chưa có dữ liệu', style: TextStyle(color: Colors.grey)),
                      ),
                    )
                  else
                    ...stats.mimeTypes.map((mime) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.category, size: 20),
                      title: Text(mime.mimeType),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Badge(label: Text('${mime.fileCount}')),
                          const SizedBox(width: 8),
                          Text(Formatters.formatBytes(mime.sizeBytes)),
                        ],
                      ),
                    )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Duplicate files
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'File trùng lặp',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      Badge(label: Text('${storage.duplicates.length}')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (storage.duplicates.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: Text('Không có file trùng lặp', style: TextStyle(color: Colors.grey)),
                      ),
                    )
                  else
                    ...storage.duplicates.map((dup) => ExpansionTile(
                      title: Text(dup['name']),
                      subtitle: Text('${Formatters.formatBytes(dup['size'])} • ${dup['files'].length} bản sao'),
                      children: [
                        ...((dup['files'] as List).map((f) => ListTile(
                          dense: true,
                          title: Text('ID: ${f['message_id']}'),
                          subtitle: Text('Tải lên: ${f['created_at']}'),
                        ))),
                      ],
                    )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}