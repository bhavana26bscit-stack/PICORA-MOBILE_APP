/// Core domain entity representing a single photo in the Picora library.
class PhotoItem {
  const PhotoItem({
    required this.id,
    required this.title,
    required this.imagePath,
    required this.isAsset,
    required this.capturedAt,
    this.location = '',
    this.notes = '',
    this.tags = const [],
    this.albumIds = const [],
    this.isFavorite = false,
    this.aspectRatio = 0.75,
  });

  final String id;
  final String title;
  final String imagePath;
  final bool isAsset;
  final DateTime capturedAt;
  final String location;
  final String notes;
  final List<String> tags;
  final List<String> albumIds;
  final bool isFavorite;
  final double aspectRatio;

  PhotoItem copyWith({
    String? id,
    String? title,
    String? imagePath,
    bool? isAsset,
    DateTime? capturedAt,
    String? location,
    String? notes,
    List<String>? tags,
    List<String>? albumIds,
    bool? isFavorite,
    double? aspectRatio,
  }) {
    return PhotoItem(
      id: id ?? this.id,
      title: title ?? this.title,
      imagePath: imagePath ?? this.imagePath,
      isAsset: isAsset ?? this.isAsset,
      capturedAt: capturedAt ?? this.capturedAt,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      tags: tags ?? this.tags,
      albumIds: albumIds ?? this.albumIds,
      isFavorite: isFavorite ?? this.isFavorite,
      aspectRatio: aspectRatio ?? this.aspectRatio,
    );
  }
}
