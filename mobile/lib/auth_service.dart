import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Tiny singleton wrapping token storage.
/// We use `flutter_secure_storage` which maps to:
///   - iOS: Keychain
///   - Android: EncryptedSharedPreferences (via AES keys in Keystore)
///
/// With `setState`-only state management, keeping auth state in a singleton
/// is the simplest pattern — otherwise every screen needs the token passed
/// down manually.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const _tokenKey = 'jwt_token';

  // AndroidOptions: force the v2 impl (EncryptedSharedPreferences-backed).
  // iOSOptions: default keychain accessibility is `unlocked`, which is fine
  // for a login token.
  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  String? _cachedToken;

  /// Call once at app startup to hydrate the cache from disk.
  Future<void> init() async {
    _cachedToken = await _storage.read(key: _tokenKey);
  }

  bool get isLoggedIn => _cachedToken != null && _cachedToken!.isNotEmpty;
  String? get token => _cachedToken;

  Future<void> setToken(String token) async {
    _cachedToken = token;
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<void> clear() async {
    _cachedToken = null;
    await _storage.delete(key: _tokenKey);
  }
}
