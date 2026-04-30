import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/university.dart';
import '../services/api/university_service.dart';
import '../services/local/database_helper.dart';

final universityServiceProvider = Provider<UniversityService>(
  (_) => UniversityService(databaseHelper: DatabaseHelper.instance),
);

final universitySearchProvider =
    FutureProvider.family<List<University>, String>((ref, country) async {
  return ref.read(universityServiceProvider).searchUniversities(country);
});
