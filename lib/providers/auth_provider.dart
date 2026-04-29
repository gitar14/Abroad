import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});
