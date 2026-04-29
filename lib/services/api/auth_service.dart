import 'package:dio/dio.dart';
import '../local/token_storage.dart';

class AuthUser {
  const AuthUser({
    required this.idUser,
    required this.name,
    required this.email,
    this.photoUrl,
  });

  final int idUser;
  final String name;
  final String email;
  final String? photoUrl;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      idUser: json['id_user'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      photoUrl: json['photo_url'] as String?,
    );
  }
}

class AuthResult {
  const AuthResult({
    required this.token,
    required this.user,
  });

  final String token;
  final AuthUser user;
}

class AuthService {
  AuthService({
    Dio? dio,
    TokenStorage? tokenStorage,
    this.baseUrl = 'http://192.168.100.21:4000',
  })  : _dio = dio ?? Dio(),
        _tokenStorage = tokenStorage ?? TokenStorage();

  final Dio _dio;
  final TokenStorage _tokenStorage;
  final String baseUrl;

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    String? photoUrl,
  }) async {
    final response = await _dio.post(
      '$baseUrl/auth/register',
      data: {
        'name': name,
        'email': email,
        'password': password,
        'photo_url': photoUrl,
      },
    );

    return _parseAndPersistAuth(response.data as Map<String, dynamic>);
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post(
      '$baseUrl/auth/login',
      data: {
        'email': email,
        'password': password,
      },
    );

    return _parseAndPersistAuth(response.data as Map<String, dynamic>);
  }

  Future<AuthUser> me() async {
    final token = await _tokenStorage.getToken();
    if (token == null) {
      throw DioException(
        requestOptions: RequestOptions(path: '$baseUrl/auth/me'),
        error: 'Missing auth token. Please login first.',
      );
    }

    final response = await _dio.get(
      '$baseUrl/auth/me',
      options: Options(
        headers: {'Authorization': 'Bearer $token'},
      ),
    );

    final data = response.data as Map<String, dynamic>;
    return AuthUser.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    await _tokenStorage.clearToken();
  }

  Future<String?> getStoredToken() {
    return _tokenStorage.getToken();
  }

  Future<AuthResult> _parseAndPersistAuth(Map<String, dynamic> responseJson) async {
    final data = responseJson['data'] as Map<String, dynamic>;
    final token = data['token'] as String;
    final user = AuthUser.fromJson(data['user'] as Map<String, dynamic>);
    await _tokenStorage.saveToken(token);
    return AuthResult(token: token, user: user);
  }
}
