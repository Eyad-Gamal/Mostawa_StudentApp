import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure key-value store for sensitive auth tokens and stable per-install device fingerprint.
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  static const _accessTokenKey = 'mostawa_access_token';
  static const _deviceFingerprintKey = 'mostawa_device_fingerprint';
  final FlutterSecureStorage _storage;

  // In-memory fallback cache so widget tests & desktop environments work reliably.
  String? _cachedToken;
  String? _cachedFingerprint;

  Future<void> saveToken(String token) async {
    _cachedToken = token;
    try {
      await _storage.write(key: _accessTokenKey, value: token);
    } catch (_) {
      // Fallback safely to in-memory token if secure keychain is unavailable in tests.
    }
  }

  Future<String?> readToken() async {
    if (_cachedToken != null) return _cachedToken;
    try {
      _cachedToken = await _storage.read(key: _accessTokenKey);
      return _cachedToken;
    } catch (_) {
      return _cachedToken;
    }
  }

  Future<void> clearToken() async {
    _cachedToken = null;
    try {
      await _storage.delete(key: _accessTokenKey);
    } catch (_) {
      // Ignore storage errors on clear.
    }
  }

  /// Stable per-install fingerprint shared between Quiz `start` and QR `scan-qr`
  /// so the backend anti-cheat device binding stays consistent across requests.
  Future<String> getOrCreateDeviceFingerprint() async {
    if (_cachedFingerprint != null && _cachedFingerprint!.isNotEmpty) {
      return _cachedFingerprint!;
    }
    try {
      final stored = await _storage.read(key: _deviceFingerprintKey);
      if (stored != null && stored.isNotEmpty) {
        _cachedFingerprint = stored;
        return stored;
      }
    } catch (_) {
      // Continue to generate in-memory fingerprint.
    }

    final rng = Random.secure();
    final hex = List.generate(
      16,
      (_) => rng.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final fingerprint = 'mostawa-dev-$hex';
    _cachedFingerprint = fingerprint;

    try {
      await _storage.write(key: _deviceFingerprintKey, value: fingerprint);
    } catch (_) {
      // Safe fallback.
    }
    return fingerprint;
  }
}

final secureStorageProvider = Provider<SecureStorageService>(
  (ref) => SecureStorageService(),
);
