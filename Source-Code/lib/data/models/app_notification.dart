/// Category driving notification icon, accent tint, and filter grouping.
enum NotificationCategory {
  discovery,
  saved,
  account,
  map,
  studio,
  system,
}

/// Persisted in-app notification representing a meaningful Picora user update.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.category,
    this.isRead = false,
    this.relatedPhotoId,
    this.actionLabel,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final NotificationCategory category;
  final bool isRead;
  final String? relatedPhotoId;
  final String? actionLabel;

  AppNotification copyWith({
    String? title,
    String? body,
    DateTime? createdAt,
    NotificationCategory? category,
    bool? isRead,
    String? relatedPhotoId,
    String? actionLabel,
  }) =>
      AppNotification(
        id: id,
        title: title ?? this.title,
        body: body ?? this.body,
        createdAt: createdAt ?? this.createdAt,
        category: category ?? this.category,
        isRead: isRead ?? this.isRead,
        relatedPhotoId: relatedPhotoId ?? this.relatedPhotoId,
        actionLabel: actionLabel ?? this.actionLabel,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'category': category.name,
        'isRead': isRead,
        'relatedPhotoId': relatedPhotoId,
        'actionLabel': actionLabel,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final rawCat = json['category'] as String? ?? 'system';
    final category = NotificationCategory.values.firstWhere(
      (c) => c.name == rawCat,
      orElse: () => NotificationCategory.system,
    );
    return AppNotification(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'Picora Update',
      body: json['body'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      category: category,
      isRead: json['isRead'] as bool? ?? false,
      relatedPhotoId: json['relatedPhotoId'] as String?,
      actionLabel: json['actionLabel'] as String?,
    );
  }

  /// Meaningful educational updates bundled for a realistic first-run experience.
  static List<AppNotification> initialSeed() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'ntf-ch-brihadeeswarar',
        title: 'Featured Exhibit: Brihadeeswarar Temple',
        body:
            'Explore the 1010 CE Chola granite monument in Thanjavur with full Dravidian architectural context and historical notes.',
        createdAt: now.subtract(const Duration(minutes: 18)),
        category: NotificationCategory.discovery,
        isRead: false,
        relatedPhotoId: 'ch-brihadeeswarar',
        actionLabel: 'Study exhibit',
      ),
      AppNotification(
        id: 'ntf-ch-bharatanatyam',
        title: 'Classical Heritage · Bharatanatyam',
        body:
            'Bharatanatyam Classical Dance is saved in your archive. Read about Natya Shastra origins, mudras, and temple traditions.',
        createdAt: now.subtract(const Duration(hours: 2, minutes: 10)),
        category: NotificationCategory.saved,
        isRead: false,
        relatedPhotoId: 'ch-bharatanatyam',
        actionLabel: 'Open guide',
      ),
      AppNotification(
        id: 'ntf-ch-nataraja',
        title: 'New Plate Added · Chola Bronze',
        body:
            'Chola Bronze Nataraja is ready in the Culture Gallery with lost-wax casting history and iconographic symbolism.',
        createdAt: now.subtract(const Duration(hours: 5)),
        category: NotificationCategory.map,
        isRead: false,
        relatedPhotoId: 'ch-nataraja',
        actionLabel: 'Inspect plate',
      ),
      AppNotification(
        id: 'ntf-ch-ajanta',
        title: 'Mural Heritage Spotlight',
        body:
            'Discover how mineral pigments preserved the 2nd-century BCE Ajanta Caves frescoes across two millennia.',
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        category: NotificationCategory.studio,
        isRead: true,
        relatedPhotoId: 'ch-ajanta',
        actionLabel: 'View murals',
      ),
      AppNotification(
        id: 'ntf-account-security',
        title: 'Offline Study Archive Protected',
        body:
            'Your account credentials are secured locally with salted SHA-256 hashing and your saved exhibits persist automatically.',
        createdAt: now.subtract(const Duration(days: 2)),
        category: NotificationCategory.account,
        isRead: true,
      ),
      AppNotification(
        id: 'ntf-ch-taj',
        title: 'Architecture Collection Updated',
        body:
            'Taj Mahal Monument has been added to Sacred Architecture with Mughal symmetry details and pietra dura craft notes.',
        createdAt: now.subtract(const Duration(days: 3, hours: 6)),
        category: NotificationCategory.discovery,
        isRead: true,
        relatedPhotoId: 'ch-taj-mahal',
        actionLabel: 'Explore monument',
      ),
    ];
  }
}
