/// Local authenticated user account stored offline without Firebase.
class AuthAccount {
  const AuthAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.username,
    required this.passwordHash,
    required this.salt,
    required this.createdAt,
    this.provider = 'email',
  });

  final String id;
  final String name;
  final String email; // normalized lowercase
  final String username; // e.g. @elenavance.film
  final String passwordHash; // salted SHA-256 hex digest
  final String salt;
  final DateTime createdAt;
  final String provider; // 'email' | 'google' | 'apple'

  AuthAccount copyWith({
    String? name,
    String? email,
    String? username,
    String? passwordHash,
    String? salt,
    DateTime? createdAt,
    String? provider,
  }) =>
      AuthAccount(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        username: username ?? this.username,
        passwordHash: passwordHash ?? this.passwordHash,
        salt: salt ?? this.salt,
        createdAt: createdAt ?? this.createdAt,
        provider: provider ?? this.provider,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'username': username,
        'passwordHash': passwordHash,
        'salt': salt,
        'createdAt': createdAt.toIso8601String(),
        'provider': provider,
      };

  factory AuthAccount.fromJson(Map<String, dynamic> json) => AuthAccount(
        id: json['id'] as String,
        name: json['name'] as String? ?? 'Picora Creator',
        email: (json['email'] as String? ?? '').trim().toLowerCase(),
        username: json['username'] as String? ?? '@creator',
        passwordHash: json['passwordHash'] as String? ?? '',
        salt: json['salt'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        provider: json['provider'] as String? ?? 'email',
      );
}

/// Active local authentication session metadata.
class AuthSession {
  const AuthSession({
    required this.accountId,
    required this.issuedAt,
    this.rememberMe = true,
  });

  final String accountId;
  final DateTime issuedAt;
  final bool rememberMe;

  Map<String, dynamic> toJson() => {
        'accountId': accountId,
        'issuedAt': issuedAt.toIso8601String(),
        'rememberMe': rememberMe,
      };

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
        accountId: json['accountId'] as String? ?? '',
        issuedAt: DateTime.tryParse(json['issuedAt'] as String? ?? '') ??
            DateTime.now(),
        rememberMe: json['rememberMe'] as bool? ?? true,
      );
}

/// Result wrapper returned by local authentication operations.
class AuthResult {
  const AuthResult._({
    this.account,
    this.errorMessage,
  });

  const AuthResult.success(AuthAccount account) : this._(account: account);
  const AuthResult.failure(String message) : this._(errorMessage: message);

  final AuthAccount? account;
  final String? errorMessage;

  bool get isSuccess => account != null && errorMessage == null;
}
