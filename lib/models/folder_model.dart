class FolderModel {
  final int id;
  final int? parentId;
  final String name;
  final String? username;
  final bool isPublic;
  final int displayOrder;
  final int? groupId;
  final DateTime? createdAt;
  final int fileCount;
  final bool isOwner;
  final int? ownerUserId;

  FolderModel({
    required this.id,
    this.parentId,
    required this.name,
    this.username,
    this.isPublic = false,
    this.displayOrder = 0,
    this.groupId,
    this.createdAt,
    this.fileCount = 0,
    this.isOwner = true,
    this.ownerUserId,
  });

  factory FolderModel.fromJson(Map<String, dynamic> json) {
    return FolderModel(
      id: json['id'] ?? 0,
      parentId: json['parent_id'],
      name: json['name'] ?? 'Unknown',
      username: json['username'],
      isPublic: json['is_public'] ?? false,
      displayOrder: json['display_order'] ?? 0,
      groupId: json['group_id'],
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      fileCount: json['file_count'] ?? 0,
      isOwner: json['is_owner'] ?? true,
      ownerUserId: json['owner_user_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parent_id': parentId,
      'name': name,
      'username': username,
      'is_public': isPublic,
      'display_order': displayOrder,
      'group_id': groupId,
      'created_at': createdAt?.toIso8601String(),
      'file_count': fileCount,
      'is_owner': isOwner,
      'owner_user_id': ownerUserId,
    };
  }
}