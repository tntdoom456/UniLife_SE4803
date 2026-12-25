import 'dart:convert';

class MaterialFolderModel {
  final String id;
  final String name;
  final int fileCount;
  final DateTime? createdAt;

  MaterialFolderModel({
    required this.id,
    required this.name,
    this.fileCount = 0,
    this.createdAt,
  });

  MaterialFolderModel copyWith({
    String? id,
    String? name,
    int? fileCount,
    DateTime? createdAt,
  }) {
    return MaterialFolderModel(
      id: id ?? this.id,
      name: name ?? this.name,
      fileCount: fileCount ?? this.fileCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'fileCount': fileCount,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }

  factory MaterialFolderModel.fromMap(Map<String, dynamic> map) {
    return MaterialFolderModel(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      fileCount: (map['fileCount'] as num?)?.toInt() ?? 0,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString())?.toLocal()
          : null,
    );
  }
}

class MaterialModel {
  final String id;
  final String? folderId;
  final String fileName;
  final String fileUrl;
  final String mimeType;
  final int fileSize;
  final DateTime createdAt;
  final DateTime updatedAt;

  MaterialModel({
    required this.id,
    this.folderId,
    required this.fileName,
    required this.fileUrl,
    required this.mimeType,
    required this.fileSize,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isImage {
    if (mimeType.toLowerCase().startsWith('image/')) return true;
    final lower = fileName.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.gif') ||
        lower.endsWith('.bmp');
  }

  String get readableSize {
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    }
    return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'folderId': folderId,
      'fileName': fileName,
      'fileUrl': fileUrl,
      'mimeType': mimeType,
      'fileSize': fileSize,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory MaterialModel.fromMap(Map<String, dynamic> map) {
    final created = map['createdAt'] != null
        ? DateTime.tryParse(map['createdAt'].toString())?.toLocal() ??
            DateTime.now()
        : DateTime.now();
    final updated = map['updatedAt'] != null
        ? DateTime.tryParse(map['updatedAt'].toString())?.toLocal() ?? created
        : created;

    return MaterialModel(
      id: map['id']?.toString() ?? '',
      folderId: map['folderId']?.toString(),
      fileName: map['fileName']?.toString() ?? '',
      fileUrl: map['fileUrl']?.toString() ?? '',
      mimeType: map['mimeType']?.toString() ?? 'application/octet-stream',
      fileSize: (map['fileSize'] as num?)?.toInt() ?? 0,
      createdAt: created,
      updatedAt: updated,
    );
  }

  String toJson() => json.encode(toMap());

  factory MaterialModel.fromJson(String source) =>
      MaterialModel.fromMap(json.decode(source));
}