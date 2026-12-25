import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';

import '../models/auth_account.dart';
import '../repositories/picora_storage.dart';

/// Offline-first authentication and session manager backed by SharedPreferences.
/// Uses per-user random salt + SHA-256 hashing so passwords are never stored in plaintext.
class LocalAuthService {
  LocalAuthService(this._storage) {
    _ensureSeedAccount();
  }

  final PicoraStorage _storage;
  final _uuid = const Uuid();
  final _random = Random.secure();

  static const String demoEmail = 'elena@picora.app';
  static const String demoPassword = 'Picora2026';

  static String _hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt::$password');
    return sha256.convert(bytes).toString();
  }

  String _generateSalt() {
    final values = List<int>.generate(16, (_) => _random.nextInt(256));
    return base64UrlEncode(values);
  }

  String _normalizeEmail(String email) => email.trim().toLowerCase();

  String _usernameFromName(String name) {
    final slug = name
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '.')
        .replaceAll(RegExp(r'^\.+|\.+$'), '');
    return '@${slug.isEmpty ? 'creator' : slug}';
  }

  List<AuthAccount> _loadAccounts() => _storage.loadAccounts();

  void _ensureSeedAccount() {
    final existing = _loadAccounts();
    if (existing.any((a) => a.email == demoEmail)) return;
    final salt = 'picora-seed-v1';
    final demo = AuthAccount(
      id: 'acc-elena-demo',
      name: 'Elena Vance',
      email: demoEmail,
      username: '@elenavance.film',
      passwordHash: _hashPassword(demoPassword, salt),
      salt: salt,
      createdAt: DateTime(2025, 4, 18),
      provider: 'email',
    );
    _storage.saveAccounts([demo, ...existing]);
  }

  /// Restores the persisted session if valid and `rememberMe` was enabled.
  AuthAccount? restoreSession() {
    final session = _storage.loadAuthSession();
    if (session == null || !session.rememberMe) return null;
    final accounts = _loadAccounts();
    for (final acc in accounts) {
      if (acc.id == session.accountId) return acc;
    }
    return null;
  }

  /// Returns all registered accounts (used for session lookup & testing).
  List<AuthAccount> get accounts => List.unmodifiable(_loadAccounts());

  /// Registers a new local user account, hashes the password, and saves it.
  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
    bool startSession = false,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = _normalizeEmail(email);

    if (cleanName.length < 2) {
      return const AuthResult.failure('Please enter your full name.');
    }
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      return const AuthResult.failure('Please enter a valid email address.');
    }
    if (password.length < 8) {
      return const AuthResult.failure(
        'Password must be at least 8 characters long.',
      );
    }

    final existing = _loadAccounts();
    if (existing.any((a) => a.email == cleanEmail)) {
      return const AuthResult.failure(
        'An account with this email already exists. Try logging in instead.',
      );
    }

    final salt = _generateSalt();
    final account = AuthAccount(
      id: 'acc-${_uuid.v4().substring(0, 8)}',
      name: cleanName,
      email: cleanEmail,
      username: _usernameFromName(cleanName),
      passwordHash: _hashPassword(password, salt),
      salt: salt,
      createdAt: DateTime.now(),
      provider: 'email',
    );

    await _storage.saveAccounts([...existing, account]);
    if (startSession) {
      await _storage.saveAuthSession(
        AuthSession(
          accountId: account.id,
          issuedAt: DateTime.now(),
          rememberMe: true,
        ),
      );
    }
    return AuthResult.success(account);
  }

  /// Authenticates an existing local user against the salted SHA-256 hash.
  Future<AuthResult> signIn({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final cleanEmail = _normalizeEmail(email);
    final accounts = _loadAccounts();

    AuthAccount? found;
    for (final acc in accounts) {
      if (acc.email == cleanEmail) {
        found = acc;
        break;
      }
    }

    if (found == null) {
      return const AuthResult.failure(
        'No account found for this email. Sign up to create one.',
      );
    }

    final expectedHash = _hashPassword(password, found.salt);
    if (found.passwordHash != expectedHash) {
      return const AuthResult.failure(
        'Incorrect password. Please double-check and try again.',
      );
    }

    await _storage.saveAuthSession(
      AuthSession(
        accountId: found.id,
        issuedAt: DateTime.now(),
        rememberMe: rememberMe,
      ),
    );
    return AuthResult.success(found);
  }

  /// Authenticates or registers a local account via a social provider button.
  Future<AuthResult> signInWithProvider({
    required String provider,
    required String name,
    required String email,
  }) async {
    final cleanEmail = _normalizeEmail(email);
    final accounts = _loadAccounts();
    for (final acc in accounts) {
      if (acc.email == cleanEmail) {
        await _storage.saveAuthSession(
          AuthSession(
            accountId: acc.id,
            issuedAt: DateTime.now(),
            rememberMe: true,
          ),
        );
        return AuthResult.success(acc);
      }
    }

    final salt = _generateSalt();
    final created = AuthAccount(
      id: 'acc-${_uuid.v4().substring(0, 8)}',
      name: name.trim(),
      email: cleanEmail,
      username: _usernameFromName(name),
      passwordHash: _hashPassword(_uuid.v4(), salt),
      salt: salt,
      createdAt: DateTime.now(),
      provider: provider,
    );
    await _storage.saveAccounts([...accounts, created]);
    await _storage.saveAuthSession(
      AuthSession(
        accountId: created.id,
        issuedAt: DateTime.now(),
        rememberMe: true,
      ),
    );
    return AuthResult.success(created);
  }

  /// Persists an active session for an existing account (e.g. after Sign Up confirmation).
  Future<void> activateSession(String accountId, {bool rememberMe = true}) async {
    await _storage.saveAuthSession(
      AuthSession(
        accountId: accountId,
        issuedAt: DateTime.now(),
        rememberMe: rememberMe,
      ),
    );
  }

  /// Keeps the stored account name/username in sync when the user edits their profile.
  Future<AuthAccount?> updateAccountMetadata({
    required String accountId,
    required String name,
    required String username,
  }) async {
    final accounts = List<AuthAccount>.from(_loadAccounts());
    final idx = accounts.indexWhere((a) => a.id == accountId);
    if (idx == -1) return null;
    final updated = accounts[idx].copyWith(name: name, username: username);
    accounts[idx] = updated;
    await _storage.saveAccounts(accounts);
    return updated;
  }

  /// Updates the password hash for an authenticated account after verifying current password.
  Future<AuthResult> changePassword({
    required String accountId,
    required String currentPassword,
    required String newPassword,
  }) async {
    if (newPassword.length < 8) {
      return const AuthResult.failure(
        'New password must be at least 8 characters long.',
      );
    }
    final accounts = List<AuthAccount>.from(_loadAccounts());
    final idx = accounts.indexWhere((a) => a.id == accountId);
    if (idx == -1) {
      return const AuthResult.failure('Account could not be found.');
    }
    final current = accounts[idx];
    if (current.provider == 'email') {
      final expectedHash = _hashPassword(currentPassword, current.salt);
      if (current.passwordHash != expectedHash) {
        return const AuthResult.failure('Current password is incorrect.');
      }
    }
    final newSalt = _generateSalt();
    final updated = current.copyWith(
      salt: newSalt,
      passwordHash: _hashPassword(newPassword, newSalt),
    );
    accounts[idx] = updated;
    await _storage.saveAccounts(accounts);
    return AuthResult.success(updated);
  }

  /// Checks if an email already exists locally (used by Forgot Password validation).
  bool emailExists(String email) {
    final clean = _normalizeEmail(email);
    return _loadAccounts().any((a) => a.email == clean);
  }

  /// Clears the active session while keeping all registered accounts intact.
  Future<void> signOut() => _storage.clearAuthSession();
}
