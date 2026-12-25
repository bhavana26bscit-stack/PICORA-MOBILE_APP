import 'photo_edit_params.dart';

/// Camera EXIF metadata displayed inside the editorial photo detail inspector.
class PhotoExif {
  const PhotoExif({
    required this.camera,
    required this.lens,
    required this.aperture,
    required this.shutter,
    required this.iso,
    required this.focalLength,
    this.filmStock,
  });

  final String camera;
  final String lens;
  final String aperture;
  final String shutter;
  final String iso;
  final String focalLength;
  final String? filmStock;

  String get shortSummary => '$focalLength · $aperture · $shutter · ISO $iso';

  Map<String, dynamic> toJson() => {
        'camera': camera,
        'lens': lens,
        'aperture': aperture,
        'shutter': shutter,
        'iso': iso,
        'focalLength': focalLength,
        'filmStock': filmStock,
      };

  factory PhotoExif.fromJson(Map<String, dynamic> json) => PhotoExif(
        camera: json['camera'] as String? ?? 'Mobile Camera',
        lens: json['lens'] as String? ?? '26mm f/1.8',
        aperture: json['aperture'] as String? ?? 'f/1.8',
        shutter: json['shutter'] as String? ?? '1/125s',
        iso: json['iso'] as String? ?? '100',
        focalLength: json['focalLength'] as String? ?? '26mm',
        filmStock: json['filmStock'] as String?,
      );
}

/// Core immutable photo entity in Picora.
class PhotoItem {
  const PhotoItem({
    required this.id,
    required this.title,
    required this.caption,
    required this.location,
    required this.category,
    required this.capturedAt,
    required this.aspectRatio,
    required this.exif,
    this.assetPath,
    this.imageBase64,
    this.toneHex = 0xFF1A56DB,
    this.tags = const [],
    this.albumIds = const [],
    this.isFavorite = false,
    this.isFeatured = false,
    this.isTrashed = false,
    this.edits = PhotoEditParams.identity,
  });

  final String id;
  final String title;
  final String caption;
  final String location;
  final String category;
  final DateTime capturedAt;
  final double aspectRatio; // width / height
  final PhotoExif exif;
  final String? assetPath;
  final String? imageBase64;
  final int toneHex;
  final List<String> tags;
  final List<String> albumIds;
  final bool isFavorite;
  final bool isFeatured;
  final bool isTrashed;
  final PhotoEditParams edits;

  PhotoItem copyWith({
    String? title,
    String? caption,
    String? location,
    String? category,
    DateTime? capturedAt,
    double? aspectRatio,
    PhotoExif? exif,
    String? assetPath,
    String? imageBase64,
    int? toneHex,
    List<String>? tags,
    List<String>? albumIds,
    bool? isFavorite,
    bool? isFeatured,
    bool? isTrashed,
    PhotoEditParams? edits,
  }) =>
      PhotoItem(
        id: id,
        title: title ?? this.title,
        caption: caption ?? this.caption,
        location: location ?? this.location,
        category: category ?? this.category,
        capturedAt: capturedAt ?? this.capturedAt,
        aspectRatio: aspectRatio ?? this.aspectRatio,
        exif: exif ?? this.exif,
        assetPath: assetPath ?? this.assetPath,
        imageBase64: imageBase64 ?? this.imageBase64,
        toneHex: toneHex ?? this.toneHex,
        tags: tags ?? this.tags,
        albumIds: albumIds ?? this.albumIds,
        isFavorite: isFavorite ?? this.isFavorite,
        isFeatured: isFeatured ?? this.isFeatured,
        isTrashed: isTrashed ?? this.isTrashed,
        edits: edits ?? this.edits,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'caption': caption,
        'location': location,
        'category': category,
        'capturedAt': capturedAt.toIso8601String(),
        'aspectRatio': aspectRatio,
        'exif': exif.toJson(),
        'assetPath': assetPath,
        'imageBase64': imageBase64,
        'toneHex': toneHex,
        'tags': tags,
        'albumIds': albumIds,
        'isFavorite': isFavorite,
        'isFeatured': isFeatured,
        'isTrashed': isTrashed,
        'edits': edits.toJson(),
      };

  factory PhotoItem.fromJson(Map<String, dynamic> json) => PhotoItem(
        id: json['id'] as String,
        title: json['title'] as String? ?? 'Untitled Frame',
        caption: json['caption'] as String? ?? '',
        location: json['location'] as String? ?? '',
        category: json['category'] as String? ?? 'Street',
        capturedAt: DateTime.tryParse(json['capturedAt'] as String? ?? '') ??
            DateTime.now(),
        aspectRatio: (json['aspectRatio'] as num?)?.toDouble() ?? 0.78,
        exif: PhotoExif.fromJson(
          (json['exif'] as Map<String, dynamic>?) ?? const {},
        ),
        assetPath: json['assetPath'] as String?,
        imageBase64: json['imageBase64'] as String?,
        toneHex: json['toneHex'] as int? ?? 0xFF1A56DB,
        tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? const [],
        albumIds: (json['albumIds'] as List<dynamic>?)?.cast<String>() ?? const [],
        isFavorite: json['isFavorite'] as bool? ?? false,
        isFeatured: json['isFeatured'] as bool? ?? false,
        isTrashed: json['isTrashed'] as bool? ?? false,
        edits: PhotoEditParams.fromJson(
          (json['edits'] as Map<String, dynamic>?) ?? const {},
        ),
      );
}
