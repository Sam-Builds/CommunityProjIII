import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class TokenStorage {
  Future<String?> readToken();
  Future<void> writeToken(String token);
  Future<void> clearToken();
}

/// In-memory token storage (used on web and in tests).
class InMemoryTokenStorage implements TokenStorage {
  String? _token;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> writeToken(String token) async {
    _token = token;
  }

  @override
  Future<void> clearToken() async {
    _token = null;
  }
}

/// Uses [FlutterSecureStorage] on native platforms and falls back to memory on web.
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'shop_pos_jwt';
  final FlutterSecureStorage _storage;
  final InMemoryTokenStorage _webFallback = InMemoryTokenStorage();

  @override
  Future<String?> readToken() async {
    if (kIsWeb) return _webFallback.readToken();
    return _storage.read(key: _tokenKey);
  }

  @override
  Future<void> writeToken(String token) async {
    if (kIsWeb) {
      await _webFallback.writeToken(token);
      return;
    }
    await _storage.write(key: _tokenKey, value: token);
  }

  @override
  Future<void> clearToken() async {
    if (kIsWeb) {
      await _webFallback.clearToken();
      return;
    }
    await _storage.delete(key: _tokenKey);
  }
}
