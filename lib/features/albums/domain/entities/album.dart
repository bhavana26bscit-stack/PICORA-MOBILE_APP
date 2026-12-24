/// Domain entity representing a user-curated photo album.
class Album {
  const Album({
    required this.id,
    required this.name,
    required this.createdAt,
    this.description = '',
  });

  final String id;
  final String name;
  final String description;
  final DateTime createdAt;

  Album copyWith({
    String? id,
    String? name,
    String? description,
    DateTime? createdAt,
  }) {
    return Album(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
