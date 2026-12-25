/// A curated album or visual collection owned by the user.
class AlbumCollection {
  const AlbumCollection({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.createdAt,
    this.accentHex = 0xFFC85A32,
    this.isPinned = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final DateTime createdAt;
  final int accentHex;
  final bool isPinned;

  AlbumCollection copyWith({
    String? title,
    String? subtitle,
    DateTime? createdAt,
    int? accentHex,
    bool? isPinned,
  }) =>
      AlbumCollection(
        id: id,
        title: title ?? this.title,
        subtitle: subtitle ?? this.subtitle,
        createdAt: createdAt ?? this.createdAt,
        accentHex: accentHex ?? this.accentHex,
        isPinned: isPinned ?? this.isPinned,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'createdAt': createdAt.toIso8601String(),
        'accentHex': accentHex,
        'isPinned': isPinned,
      };

  factory AlbumCollection.fromJson(Map<String, dynamic> json) => AlbumCollection(
        id: json['id'] as String,
        title: json['title'] as String? ?? 'Collection',
        subtitle: json['subtitle'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        accentHex: json['accentHex'] as int? ?? 0xFFC85A32,
        isPinned: json['isPinned'] as bool? ?? false,
      );
}
