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

  /// Meaningful initial updates bundled for a realistic first-run experience.
  static List<AppNotification> initialSeed() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'ntf-santorini-dawn',
        title: 'Featured Destination: Oia, Santorini',
        body:
            'Aegean Blue Domes is now highlighted in your Home showcase with best-light photography notes for 07:15 AM.',
        createdAt: now.subtract(const Duration(minutes: 18)),
        category: NotificationCategory.discovery,
        isRead: false,
        relatedPhotoId: 'ph-santorini-oia',
        actionLabel: 'View place',
      ),
      AppNotification(
        id: 'ntf-positano-light',
        title: 'Golden Hour Alert · Positano',
        body:
            'First Light over Positano is saved in your favourites. Check sunrise framing tips and lens settings before your next shoot.',
        createdAt: now.subtract(const Duration(hours: 2, minutes: 10)),
        category: NotificationCategory.saved,
        isRead: false,
        relatedPhotoId: 'ph-amalfi-positano',
        actionLabel: 'Open guide',
      ),
      AppNotification(
        id: 'ntf-map-kyoto',
        title: 'New Map Pin Ready · Kyoto',
        body:
            'Lanterns After Rain is pinned on your interactive Photo Atlas with exact Gion coordinates and rain reflection tips.',
        createdAt: now.subtract(const Duration(hours: 5)),
        category: NotificationCategory.map,
        isRead: false,
        relatedPhotoId: 'ph-kyoto-rain',
        actionLabel: 'Inspect spot',
      ),
      AppNotification(
        id: 'ntf-studio-tip',
        title: 'Darkroom Studio Tip',
        body:
            'Try the Cine 800T preset with gentle vignette on evening street scenes for crisp shadows and glowing highlights.',
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        category: NotificationCategory.studio,
        isRead: true,
        relatedPhotoId: 'ph-street-golden',
        actionLabel: 'Preview frame',
      ),
      AppNotification(
        id: 'ntf-account-security',
        title: 'Offline Archive Protected',
        body:
            'Your account credentials are secured locally with salted SHA-256 hashing and your saved places persist automatically.',
        createdAt: now.subtract(const Duration(days: 2)),
        category: NotificationCategory.account,
        isRead: true,
      ),
      AppNotification(
        id: 'ntf-dolomites-added',
        title: 'Alpine Collection Updated',
        body:
            'Seceda Wildflower Ridge has been added to High Places with full camera EXIF metadata and seasonal travel guidance.',
        createdAt: now.subtract(const Duration(days: 3, hours: 6)),
        category: NotificationCategory.discovery,
        isRead: true,
        relatedPhotoId: 'ph-dolomites-seceda',
        actionLabel: 'Explore ridge',
      ),
    ];
  }
}
