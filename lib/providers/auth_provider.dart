import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api/auth_service.dart';
import '../services/local/biometric_service.dart';
import '../services/local/token_storage.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});

final authStateProvider = FutureProvider<bool>((ref) async {
  final token = await ref.read(tokenStorageProvider).getToken();
  return token != null && token.isNotEmpty;
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final biometricServiceProvider = Provider<BiometricService>((ref) {
  return BiometricService();
});
