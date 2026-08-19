class FileModel {
  final int id;
  final int messageId;
  final int? folderId;
  final String name;
  final int size;
  final String? mimeType;
  final String? fileExt;
  final DateTime? createdAt;
  final String encryptionState;
  final bool isFavorite;
  final bool isPinned;
  final String? folderName;
  final bool canManage;
  final int? ownerUserId;
  final int? uploadedByUserId;

  FileModel({
    required this.id,
    required this.messageId,
    this.folderId,
    required this.name,
    required this.size,
    this.mimeType,
    this.fileExt,
    this.createdAt,
    this.encryptionState = 'plain',
    this.isFavorite = false,
    this.isPinned = false,
    this.folderName,
    this.canManage = false,
    this.ownerUserId,
    this.uploadedByUserId,
  });

  factory FileModel.fromJson(Map<String, dynamic> json) {
    return FileModel(
      id: json['id'] ?? 0,
      messageId: json['message_id'] ?? json['id'] ?? 0,
      folderId: json['folder_id'],
      name: json['name'] ?? 'Unknown',
      size: json['size'] ?? 0,
      mimeType: json['mime_type'],
      fileExt: json['file_ext'],
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      encryptionState: json['encryption_state'] ?? 'plain',
      isFavorite: json['is_favorite'] ?? false,
      isPinned: json['is_pinned'] ?? false,
      folderName: json['folder_name'],
      canManage: json['can_manage'] ?? false,
      ownerUserId: json['owner_user_id'],
      uploadedByUserId: json['uploaded_by_user_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'message_id': messageId,
      'folder_id': folderId,
      'name': name,
      'size': size,
      'mime_type': mimeType,
      'file_ext': fileExt,
      'created_at': createdAt?.toIso8601String(),
      'encryption_state': encryptionState,
      'is_favorite': isFavorite,
      'is_pinned': isPinned,
      'folder_name': folderName,
      'can_manage': canManage,
      'owner_user_id': ownerUserId,
      'uploaded_by_user_id': uploadedByUserId,
    };
  }
}