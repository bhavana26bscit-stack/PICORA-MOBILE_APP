import '../../domain/entities/photo_item.dart';

/// Serializable data model mapping PhotoItem to and from JSON.
class PhotoItemModel extends PhotoItem {
  const PhotoItemModel({
    required super.id,
    required super.title,
    required super.imagePath,
    required super.isAsset,
    required super.capturedAt,
    super.location,
    super.notes,
    super.tags,
    super.albumIds,
    super.isFavorite,
    super.aspectRatio,
  });

  factory PhotoItemModel.fromEntity(PhotoItem entity) {
    return PhotoItemModel(
      id: entity.id,
      title: entity.title,
      imagePath: entity.imagePath,
      isAsset: entity.isAsset,
      capturedAt: entity.capturedAt,
      location: entity.location,
      notes: entity.notes,
      tags: List<String>.unmodifiable(entity.tags),
      albumIds: List<String>.unmodifiable(entity.albumIds),
      isFavorite: entity.isFavorite,
      aspectRatio: entity.aspectRatio,
    );
  }

  factory PhotoItemModel.fromJson(Map<String, dynamic> json) {
    return PhotoItemModel(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'Untitled',
      imagePath: json['imagePath'] as String,
      isAsset: json['isAsset'] as bool? ?? false,
      capturedAt: DateTime.tryParse(json['capturedAt'] as String? ?? '') ??
          DateTime.now(),
      location: json['location'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      albumIds: (json['albumIds'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      isFavorite: json['isFavorite'] as bool? ?? false,
      aspectRatio: (json['aspectRatio'] as num?)?.toDouble() ?? 0.75,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'imagePath': imagePath,
      'isAsset': isAsset,
      'capturedAt': capturedAt.toIso8601String(),
      'location': location,
      'notes': notes,
      'tags': tags,
      'albumIds': albumIds,
      'isFavorite': isFavorite,
      'aspectRatio': aspectRatio,
    };
  }

  PhotoItem toEntity() => PhotoItem(
        id: id,
        title: title,
        imagePath: imagePath,
        isAsset: isAsset,
        capturedAt: capturedAt,
        location: location,
        notes: notes,
        tags: tags,
        albumIds: albumIds,
        isFavorite: isFavorite,
        aspectRatio: aspectRatio,
      );
}
