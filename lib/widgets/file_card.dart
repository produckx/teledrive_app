import 'package:flutter/material.dart';
import '../models/file_model.dart';
import '../utils/file_icons.dart';
import '../utils/formatters.dart';

class FileCard extends StatelessWidget {
  final FileModel file;
  final VoidCallback? onTap;
  final VoidCallback? onDownload;
  final VoidCallback? onDelete;

  const FileCard({
    Key? key,
    required this.file,
    this.onTap,
    this.onDownload,
    this.onDelete,
  }) : super(key: key);

  IconData _getFileIcon() => FileIcons.fromMimeType(file.mimeType);

  Color _getIconColor() => FileIcons.colorFromMimeType(file.mimeType);

  @override
  Widget build(BuildContext context) {
    final color = _getIconColor();
    final isEncrypted = file.encryptionState != 'plain';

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
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_getFileIcon(), color: color, size: 24),
          ),
          title: Row(
            children: [
              if (isEncrypted) ...[
                const Icon(Icons.lock, size: 14, color: Colors.amber),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Text(
                  file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              children: [
                Text(
                  Formatters.formatBytes(file.size),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                Text(
                  '  •  ',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                ),
                Text(
                  Formatters.formatDateOnly(file.createdAt),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          trailing: file.canManage || onDownload != null || onDelete != null
              ? PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, size: 20, color: Colors.grey.shade600),
                  onSelected: (value) {
                    if (value == 'download' && onDownload != null) onDownload!();
                    if (value == 'delete' && onDelete != null) onDelete!();
                  },
                  itemBuilder: (context) => [
                    if (onDownload != null)
                      const PopupMenuItem(
                        value: 'download',
                        child: Row(children: [Icon(Icons.download, size: 20), SizedBox(width: 8), Text('Tải xuống')]),
                      ),
                    if (onDelete != null) ...[
                      const PopupMenuDivider(),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(children: [Icon(Icons.delete_outline, color: Colors.red, size: 20), SizedBox(width: 8), Text('Xóa', style: TextStyle(color: Colors.red))]),
                      ),
                    ],
                  ],
                )
              : null,
        ),
      ),
    );
  }
}