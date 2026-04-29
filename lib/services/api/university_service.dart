import 'package:dio/dio.dart';
import '../../models/university.dart';
import '../local/database_helper.dart';

class UniversityService {
  UniversityService({
    Dio? dio,
    DatabaseHelper? databaseHelper,
  })  : _dio = dio ?? Dio(),
        _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  final Dio _dio;
  final DatabaseHelper _databaseHelper;
  bool _lastSearchUsedOffline = false;

  bool get lastSearchUsedOffline => _lastSearchUsedOffline;

  Future<List<University>> searchUniversities(String country) async {
    try {
      final response = await _dio.get(
        'https://universities.hipolabs.com/search',
        queryParameters: {'country': country},
      );

      final data = response.data as List<dynamic>;
      final universities = data
          .map((item) => University.fromJson(item as Map<String, dynamic>))
          .toList();

      await _databaseHelper.clearCachedUniversities();
      await _databaseHelper.cacheUniversities(universities);
      _lastSearchUsedOffline = false;
      return universities;
    } catch (_) {
      final cached = await _databaseHelper.getCachedUniversities();
      if (cached.isNotEmpty) {
        _lastSearchUsedOffline = true;
        return cached;
      }
      rethrow;
    }
  }
}


