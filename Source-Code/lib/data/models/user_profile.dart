/// Creator profile & local personalization preferences.
class UserProfile {
  const UserProfile({
    this.name = 'Elena Vance',
    this.handle = '@elenavance.film',
    this.bio =
        'Culture & heritage learner exploring classical dance, temple architecture, handloom craft, and living traditions.',
    this.location = 'Chennai, Tamil Nadu',
    this.phone = '+91 98400 12345',
    this.primaryCamera = 'Heritage Research & Field Archive',
    this.avatarAsset = '',
    this.avatarBase64,
  });

  final String name;
  final String handle;
  final String bio;
  final String location;
  final String phone;
  final String primaryCamera;
  final String avatarAsset;
  final String? avatarBase64;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'P';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserProfile copyWith({
    String? name,
    String? handle,
    String? bio,
    String? location,
    String? phone,
    String? primaryCamera,
    String? avatarAsset,
    String? avatarBase64,
    bool clearAvatar = false,
  }) =>
      UserProfile(
        name: name ?? this.name,
        handle: handle ?? this.handle,
        bio: bio ?? this.bio,
        location: location ?? this.location,
        phone: phone ?? this.phone,
        primaryCamera: primaryCamera ?? this.primaryCamera,
        avatarAsset: avatarAsset ?? this.avatarAsset,
        avatarBase64: clearAvatar ? null : (avatarBase64 ?? this.avatarBase64),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'handle': handle,
        'bio': bio,
        'location': location,
        'phone': phone,
        'primaryCamera': primaryCamera,
        'avatarAsset': avatarAsset,
        'avatarBase64': avatarBase64,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: json['name'] as String? ?? 'Elena Vance',
        handle: json['handle'] as String? ?? '@elenavance.film',
        bio: json['bio'] as String? ?? '',
        location: json['location'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        primaryCamera: json['primaryCamera'] as String? ?? '',
        avatarAsset: json['avatarAsset'] as String? ?? '',
        avatarBase64: json['avatarBase64'] as String?,
      );
}
