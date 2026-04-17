import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

/// Picks the right base URL for the backend depending on where the
/// Flutter app is actually running.
///
/// - Android emulator cannot see the host machine at `localhost`. It reaches
///   the host via the special alias `10.0.2.2`.
/// - iOS simulator shares the host network, so `localhost` works.
/// - A real physical device would need your Mac's LAN IP — override
///   `API_BASE` at build time if you're testing on hardware:
///     flutter run --dart-define=API_BASE=http://192.168.1.42:3000
String _resolveBaseUrl() {
  const override = String.fromEnvironment('API_BASE');
  if (override.isNotEmpty) return override;
  if (kIsWeb) return 'http://localhost:3000';
  if (Platform.isAndroid) return 'http://10.0.2.2:3000';
  return 'http://localhost:3000';
}

final String apiBaseUrl = _resolveBaseUrl();

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});
  @override
  String toString() => message;
}

class ApiClient {
  /// POST /register → returns the created user (id, name, email, created_at).
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    return _post('/register', {'name': name, 'email': email, 'password': password});
  }

  /// POST /login → returns { token: "..." }.
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    return _post('/login', {'email': email, 'password': password});
  }

  static Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final uri = Uri.parse('$apiBaseUrl$path');
    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    Map<String, dynamic> decoded;
    try {
      decoded = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException('Bad server response', statusCode: res.statusCode);
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return decoded;
    }
    throw ApiException(
      decoded['error']?.toString() ?? 'Request failed',
      statusCode: res.statusCode,
    );
  }
}
