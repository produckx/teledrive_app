import 'package:flutter/material.dart';
import '../models/folder_model.dart';

class FolderCard extends StatelessWidget {
  final FolderModel folder;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onRename;
  final VoidCallback? onToggleVisibility;

  const FolderCard({
    Key? key,
    required this.folder,
    this.onTap,
    this.onDelete,
    this.onRename,
    this.onToggleVisibility,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      elevation: 0.5,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.folder, color: Colors.amber, size: 24),
          ),
          title: Text(
            folder.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              '${folder.fileCount} file • ${folder.isPublic ? 'Công khai' : 'Riêng tư'}',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ),
          trailing: folder.isOwner
              ? PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, size: 20, color: Colors.grey.shade600),
                  onSelected: (value) {
                    if (value == 'rename' && onRename != null) onRename!();
                    if (value == 'delete' && onDelete != null) onDelete!();
                    if (value == 'visibility' && onToggleVisibility != null) {
                      onToggleVisibility!();
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'visibility',
                      child: Row(children: [
                        Icon(folder.isPublic ? Icons.lock_outline : Icons.public, size: 20),
                        const SizedBox(width: 8),
                        Text(folder.isPublic ? 'Chuyển riêng tư' : 'Công khai thư mục'),
                      ]),
                    ),
                    const PopupMenuItem(
                      value: 'rename',
                      child: Row(children: [Icon(Icons.edit_outlined, size: 20), SizedBox(width: 8), Text('Đổi tên')]),
                    ),
                    const PopupMenuDivider(),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(children: [Icon(Icons.delete_outline, color: Colors.red, size: 20), SizedBox(width: 8), Text('Xóa', style: TextStyle(color: Colors.red))]),
                    ),
                  ],
                )
              : const Icon(Icons.lock_outline, size: 18, color: Colors.grey),
        ),
      ),
    );
  }
}