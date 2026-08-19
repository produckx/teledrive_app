class StorageStats {
  final int totalStorageUsedBytes;
  final int totalFileCount;
  final List<FolderStat> folders;
  final List<MimeStat> mimeTypes;

  StorageStats({
    required this.totalStorageUsedBytes,
    required this.totalFileCount,
    required this.folders,
    required this.mimeTypes,
  });

  factory StorageStats.fromJson(Map<String, dynamic> json) {
    return StorageStats(
      totalStorageUsedBytes: json['total_storage_used_bytes'] ?? 0,
      totalFileCount: json['total_file_count'] ?? 0,
      folders: (json['folders'] as List)
          .map((e) => FolderStat.fromJson(e))
          .toList(),
      mimeTypes: (json['mime_types'] as List)
          .map((e) => MimeStat.fromJson(e))
          .toList(),
    );
  }
}

class FolderStat {
  final int? id;
  final String name;
  final int fileCount;
  final int sizeBytes;

  FolderStat({
    this.id,
    required this.name,
    required this.fileCount,
    required this.sizeBytes,
  });

  factory FolderStat.fromJson(Map<String, dynamic> json) {
    return FolderStat(
      id: json['id'],
      name: json['name'] ?? 'Unknown',
      fileCount: json['file_count'] ?? 0,
      sizeBytes: json['size_bytes'] ?? 0,
    );
  }
}

class MimeStat {
  final String mimeType;
  final int fileCount;
  final int sizeBytes;

  MimeStat({
    required this.mimeType,
    required this.fileCount,
    required this.sizeBytes,
  });

  factory MimeStat.fromJson(Map<String, dynamic> json) {
    return MimeStat(
      mimeType: json['mime_type'] ?? 'application/octet-stream',
      fileCount: json['file_count'] ?? 0,
      sizeBytes: json['size_bytes'] ?? 0,
    );
  }
}