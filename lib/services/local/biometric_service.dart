import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class BiometricService {
  BiometricService({
    LocalAuthentication? auth,
    FlutterSecureStorage? storage,
  })  : _auth = auth ?? LocalAuthentication(),
        _storage = storage ?? const FlutterSecureStorage();

  static const _enabledKey = 'biometric_enabled';
  static const _emailKey = 'biometric_email';
  static const _tokenKey = 'biometric_token';
  final LocalAuthentication _auth;
  final FlutterSecureStorage _storage;

  Future<bool> isEnabled() async {
    return (await _storage.read(key: _enabledKey)) == 'true';
  }

  Future<void> setEnabled(bool enabled) async {
    await _storage.write(key: _enabledKey, value: enabled ? 'true' : 'false');
  }

  Future<void> saveAccountSession({
    required String email,
    required String token,
  }) async {
    await _storage.write(key: _emailKey, value: email);
    await _storage.write(key: _tokenKey, value: token);
    await setEnabled(true);
  }

  Future<String?> getSavedEmail() {
    return _storage.read(key: _emailKey);
  }

  Future<String?> getSavedToken() {
    return _storage.read(key: _tokenKey);
  }

  Future<void> clearSavedAccount() async {
    await _storage.delete(key: _emailKey);
    await _storage.delete(key: _tokenKey);
    await setEnabled(false);
  }

  Future<bool> canAuthenticate() async {
    return await _auth.canCheckBiometrics || await _auth.isDeviceSupported();
  }

  Future<bool> authenticate() async {
    if (!await canAuthenticate()) return false;
    return _auth.authenticate(
      localizedReason: 'Unlock Study Abroad Companion',
      options: const AuthenticationOptions(
        biometricOnly: false,
        stickyAuth: true,
      ),
    );
  }
}
