import '../../domain/entities/album.dart';

class AlbumModel extends Album {
  const AlbumModel({
    required super.id,
    required super.name,
    required super.createdAt,
    super.description,
  });

  factory AlbumModel.fromEntity(Album album) {
    return AlbumModel(
      id: album.id,
      name: album.name,
      description: album.description,
      createdAt: album.createdAt,
    );
  }

  factory AlbumModel.fromJson(Map<String, dynamic> json) {
    return AlbumModel(
      id: json['id'] as String,
      name: json['name'] as String? ?? 'Untitled album',
      description: json['description'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'createdAt': createdAt.toIso8601String(),
      };

  Album toEntity() => Album(
        id: id,
        name: name,
        description: description,
        createdAt: createdAt,
      );
}
