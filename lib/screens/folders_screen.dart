import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/folders_provider.dart';
import '../widgets/folder_card.dart';

class FoldersScreen extends StatefulWidget {
  const FoldersScreen({Key? key}) : super(key: key);

  @override
  State<FoldersScreen> createState() => _FoldersScreenState();
}

class _FoldersScreenState extends State<FoldersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Chỉ tải khi chưa có dữ liệu — không tự tải lại khi chuyển tab
      if (!context.read<FoldersProvider>().hasLoaded) {
        context.read<FoldersProvider>().loadFolders();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final foldersProvider = context.watch<FoldersProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Text(
                'Thư mục',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: _showCreateFolderDialog,
                icon: const Icon(Icons.add),
                label: const Text('Tạo mới'),
              ),
            ],
          ),
        ),
        Expanded(
          child: foldersProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : foldersProvider.folders.isEmpty
                  ? const Center(
                      child: Text('Chưa có thư mục nào', style: TextStyle(color: Colors.grey)),
                    )
                  : ListView.builder(
                      itemCount: foldersProvider.folders.length,
                      itemBuilder: (context, index) {
                        final folder = foldersProvider.folders[index];
                        return FolderCard(
                          folder: folder,
                          onRename: () => _showRenameFolderDialog(folder),
                          onDelete: () => _deleteFolder(folder.id, folder.name),
                          onToggleVisibility: () => _toggleVisibility(folder),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Future<void> _showCreateFolderDialog() async {
    final controller = TextEditingController();
    final isPublic = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tạo thư mục mới'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Tên thư mục',
            hintText: 'vd: Tài liệu học tập',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Tạo'),
          ),
        ],
      ),
    );

    if (isPublic == true) {
      final name = controller.text.trim();
      if (name.isEmpty) return;
      final success = await context.read<FoldersProvider>().createFolder(name: name);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Thư mục đã được tạo')),
        );
      }
    }
  }

  Future<void> _toggleVisibility(dynamic folder) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(folder.isPublic ? 'Chuyển riêng tư?' : 'Công khai thư mục?'),
        content: Text(
          folder.isPublic
              ? 'Mọi người sẽ không còn thấy thư mục này.'
              : 'Mọi người sẽ thấy thư mục này.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(folder.isPublic ? 'Chuyển riêng tư' : 'Công khai'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await context
          .read<FoldersProvider>()
          .toggleVisibility(folder.id, isPublic: !folder.isPublic);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(folder.isPublic ? 'Đã chuyển riêng tư' : 'Đã công khai')),
        );
      }
    }
  }

  Future<void> _showRenameFolderDialog(dynamic folder) async {
    final controller = TextEditingController(text: folder.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đổi tên thư mục'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Tên mới'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Đổi tên'),
          ),
        ],
      ),
    );

    if (name != null && name.isNotEmpty && name != folder.name) {
      final success = await context.read<FoldersProvider>().renameFolder(folder.id, name);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã đổi tên thư mục')),
        );
      }
    }
  }

  Future<void> _deleteFolder(int folderId, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa thư mục?'),
        content: Text('Bạn có chắc muốn xóa "$name"?'),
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
      final success = await context.read<FoldersProvider>().deleteFolder(folderId);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã xóa thư mục')),
        );
      }
    }
  }
}