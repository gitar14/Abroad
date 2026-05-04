import 'package:dio/dio.dart';
import '../../models/scholarship.dart';

class ScholarshipApiException implements Exception {
  const ScholarshipApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class ScholarshipService {
  ScholarshipService([Dio? dio])
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 12),
                receiveTimeout: const Duration(seconds: 20),
              ),
            );

  static const _apiKey = String.fromEnvironment('SCHOLARSHIP_API_KEY');
  final Dio _dio;

  Future<List<Scholarship>> search({
    required String query,
    required String country,
    required String level,
    required String deadline,
  }) async {
    if (_apiKey.isEmpty) {
      return _searchLocal(query: query, country: country, level: level);
    }

    try {
      final response = await _dio.post(
        'https://api.scholarshipapi.com/v1/search',
        options: Options(
          headers: {
            'Authorization': 'Bearer $_apiKey',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'q': [
            query,
            if (country != 'Any') country,
            if (level != 'Any') level,
          ].where((part) => part.trim().isNotEmpty).join(' '),
          'limit': 20,
          if (deadline != 'Any') 'status': 'open',
        },
      );

      final hits = response.data['hits'];
      if (hits is! List) return const [];
      return hits
          .whereType<Map>()
          .map((item) => Scholarship.fromApi(Map<String, dynamic>.from(item)))
          .where((item) => _matches(item, country, level))
          .toList();
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 401) {
        return _searchLocal(query: query, country: country, level: level);
      }
      return _searchLocal(query: query, country: country, level: level);
    }
  }

  List<Scholarship> _searchLocal({
    required String query,
    required String country,
    required String level,
  }) {
    final keyword = query.trim().toLowerCase();
    return curatedScholarships.where((item) {
      final queryOk = keyword.isEmpty ||
          item.name.toLowerCase().contains(keyword) ||
          item.provider.toLowerCase().contains(keyword) ||
          item.summary.toLowerCase().contains(keyword) ||
          item.country.toLowerCase().contains(keyword) ||
          item.level.toLowerCase().contains(keyword);
      return queryOk && _matches(item, country, level);
    }).toList();
  }

  bool _matches(Scholarship item, String country, String level) {
    final countryOk = country == 'Any' ||
        item.country.toLowerCase().contains(country.toLowerCase());
    final levelOk = level == 'Any' ||
        item.level.toLowerCase().contains(level.toLowerCase());
    return countryOk && levelOk;
  }
}

const curatedScholarships = [
  Scholarship(
    name: 'Chevening Scholarship',
    provider: 'Chevening Awards',
    country: 'UK',
    level: 'Master',
    status: 'open',
    deadlineLabel: 'Nov 07',
    summary:
        'Fully funded Master degree in the United Kingdom for future leaders.',
    url: 'https://www.chevening.org/scholarships/',
  ),
  Scholarship(
    name: 'Fulbright Foreign Student Program',
    provider: 'Fulbright',
    country: 'USA',
    level: 'Graduate',
    status: 'open',
    deadlineLabel: 'Oct 15',
    summary:
        'Graduate study, research, and teaching assistantship opportunities in the United States.',
    url: 'https://foreign.fulbrightonline.org/',
  ),
  Scholarship(
    name: 'Erasmus Mundus Joint Masters',
    provider: 'European Union',
    country: 'Europe',
    level: 'Master',
    status: 'open',
    deadlineLabel: 'Jan-Mar',
    summary:
        'EU-funded international Master programs across partner universities in Europe.',
    url:
        'https://www.eacea.ec.europa.eu/scholarships/erasmus-mundus-catalogue_en',
  ),
  Scholarship(
    name: 'Australia Awards Scholarship',
    provider: 'Australian Government',
    country: 'Australia',
    level: 'Postgraduate',
    status: 'open',
    deadlineLabel: 'Apr 30',
    summary:
        'Long-term development awards for study at participating Australian institutions.',
    url: 'https://www.dfat.gov.au/people-to-people/australia-awards',
  ),
  Scholarship(
    name: 'MEXT Scholarship',
    provider: 'Government of Japan',
    country: 'Japan',
    level: 'Undergraduate',
    status: 'open',
    deadlineLabel: 'May-Jun',
    summary:
        'Japanese government scholarship for undergraduate and postgraduate study in Japan.',
    url: 'https://www.studyinjapan.go.jp/en/planning/scholarship/',
  ),
  Scholarship(
    name: 'DAAD Scholarship',
    provider: 'DAAD',
    country: 'Germany',
    level: 'Master',
    status: 'open',
    deadlineLabel: 'Varies',
    summary:
        'Funding for international graduates pursuing study and research in Germany.',
    url: 'https://www.daad.de/en/studying-in-germany/scholarships/',
  ),
  Scholarship(
    name: 'LPDP Scholarship',
    provider: 'Kementerian Keuangan RI',
    country: 'Global',
    level: 'Master',
    status: 'open',
    deadlineLabel: 'Batch schedule',
    summary:
        'Indonesian government scholarship for Master and Doctoral programs at selected universities.',
    url: 'https://lpdp.kemenkeu.go.id/',
  ),
  Scholarship(
    name: 'GKS Global Korea Scholarship',
    provider: 'NIIED Korea',
    country: 'Korea',
    level: 'Undergraduate',
    status: 'open',
    deadlineLabel: 'Sep-Oct',
    summary:
        'Korean government scholarship for undergraduate and graduate programs.',
    url: 'https://www.studyinkorea.go.kr/',
  ),
];
