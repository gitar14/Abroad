import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../local/token_storage.dart';

class AuthApiException implements Exception {
  const AuthApiException(this.message, {this.isConnectionError = false});

  final String message;
  final bool isConnectionError;

  @override
  String toString() => message;
}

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

class FeedbackEntry {
  const FeedbackEntry({
    required this.kritik,
    required this.saran,
    required this.status,
    required this.createdAt,
  });

  final String kritik;
  final String saran;
  final String status;
  final String createdAt;

  factory FeedbackEntry.fromJson(Map<String, dynamic> json) {
    return FeedbackEntry(
      kritik: json['kritik']?.toString() ?? '',
      saran: json['saran']?.toString() ?? '',
      status: json['status']?.toString() ?? 'submitted',
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class AuthService {
  AuthService({
    Dio? dio,
    TokenStorage? tokenStorage,
    String? baseUrl,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 8),
                receiveTimeout: const Duration(seconds: 8),
                sendTimeout: const Duration(seconds: 8),
              ),
            ),
        _tokenStorage = tokenStorage ?? TokenStorage(),
        _configuredBaseUrl = _normalizeBaseUrl(
          baseUrl ??
              (_dartDefinedBaseUrl.isNotEmpty
                  ? _dartDefinedBaseUrl
                  : _defaultBaseUrl()),
        );

  final Dio _dio;
  final TokenStorage _tokenStorage;
  String get baseUrl => _configuredBaseUrl;

  static const String _dartDefinedBaseUrl =
      String.fromEnvironment('API_BASE_URL');
  final String _configuredBaseUrl;

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    String? photoUrl,
  }) async {
    try {
      final response = await _dio.post(
        '$baseUrl/auth/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'photo_url': photoUrl,
        },
      );

      return _parseAndPersistAuth(_asMap(response.data));
    } on DioException catch (error) {
      throw _toAuthException(error);
    } on FormatException {
      throw const AuthApiException(
          'Invalid response from server. Please try again.');
    }
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '$baseUrl/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      return _parseAndPersistAuth(_asMap(response.data));
    } on DioException catch (error) {
      throw _toAuthException(error);
    } on FormatException {
      throw const AuthApiException(
          'Invalid response from server. Please try again.');
    }
  }

  Future<AuthUser> me() async {
    final token = await _tokenStorage.getToken();
    if (token == null) {
      throw DioException(
        requestOptions: RequestOptions(path: '$baseUrl/auth/me'),
        error: 'Missing auth token. Please login first.',
      );
    }

    try {
      final response = await _dio.get(
        '$baseUrl/auth/me',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      final data = _asMap(response.data);
      return AuthUser.fromJson(_asMap(data['data']));
    } on DioException catch (error) {
      throw _toAuthException(error);
    } on FormatException {
      throw const AuthApiException(
          'Invalid response from server. Please login again.');
    }
  }

  Future<void> logout() async {
    await _tokenStorage.clearToken();
  }

  Future<void> submitFeedback({
    required String kritik,
    required String saran,
  }) async {
    final token = await _tokenStorage.getToken();
    if (token == null) {
      throw const AuthApiException('Missing auth token. Please login first.');
    }

    try {
      await _dio.post(
        '$baseUrl/auth/feedback',
        data: {
          'kritik': kritik,
          'saran': saran,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (error) {
      throw _toAuthException(error);
    }
  }

  Future<List<FeedbackEntry>> getFeedbackHistory() async {
    final token = await _tokenStorage.getToken();
    if (token == null) {
      throw const AuthApiException('Missing auth token. Please login first.');
    }

    try {
      final response = await _dio.get(
        '$baseUrl/auth/feedback',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final data = _asMap(response.data)['data'];
      if (data is! List) return const [];
      return data
          .whereType<Map>()
          .map(
              (item) => FeedbackEntry.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } on DioException catch (error) {
      throw _toAuthException(error);
    }
  }

  Future<String?> getStoredToken() {
    return _tokenStorage.getToken();
  }

  Future<AuthResult> _parseAndPersistAuth(
      Map<String, dynamic> responseJson) async {
    final data = _asMap(responseJson['data']);
    final token = data['token'] as String;
    final user = AuthUser.fromJson(_asMap(data['user']));
    await _tokenStorage.saveToken(token);
    return AuthResult(token: token, user: user);
  }

  AuthApiException _toAuthException(DioException error) {
    final type = error.type;
    if (type == DioExceptionType.connectionTimeout ||
        type == DioExceptionType.receiveTimeout ||
        type == DioExceptionType.sendTimeout ||
        type == DioExceptionType.connectionError ||
        error.response == null) {
      return AuthApiException(
        'Cannot connect to server. Check backend URL ($baseUrl) and server status.',
        isConnectionError: true,
      );
    }

    final responseData = error.response?.data;
    if (responseData is Map<String, dynamic>) {
      final message = responseData['message'];
      if (message is String && message.trim().isNotEmpty) {
        return AuthApiException(message);
      }
    }

    return AuthApiException(
        'Request failed with status ${error.response?.statusCode ?? 'unknown'}.');
  }

  static Map<String, dynamic> _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    throw const FormatException('Expected a JSON object');
  }

  static String _normalizeBaseUrl(String value) {
    return value.trim().replaceFirst(RegExp(r'/$'), '');
  }

  static String _defaultBaseUrl() {
    if (kIsWeb) {
      final host = Uri.base.host;
      final scheme = Uri.base.scheme == 'https' ? 'https' : 'http';
      if (host.isNotEmpty && host != 'localhost' && host != '127.0.0.1') {
        return '$scheme://$host:4000';
      }
      return 'http://localhost:4000';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:4000';
    }

    return 'http://localhost:4000';
  }
}
