import 'package:dio/dio.dart';

class StudyToolsService {
  StudyToolsService([Dio? dio])
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 8),
                receiveTimeout: const Duration(seconds: 8),
              ),
            );

  final Dio _dio;

  Future<Map<String, double>> fetchUsdRates() async {
    final response = await _dio.get('https://open.er-api.com/v6/latest/USD');
    final rates = response.data['rates'] as Map;
    return {
      'IDR': (rates['IDR'] as num).toDouble(),
      'USD': 1,
      'GBP': (rates['GBP'] as num).toDouble(),
      'JPY': (rates['JPY'] as num).toDouble(),
    };
  }

  Future<Map<String, DateTime>> fetchTimezones() async {
    final nowUtc = DateTime.now().toUtc();
    DateTime london = nowUtc;

    try {
      final response =
          await _dio.get('http://worldtimeapi.org/api/timezone/Europe/London');
      final datetime = response.data['datetime'] as String?;
      if (datetime != null) {
        london = DateTime.parse(datetime);
      }
    } catch (_) {
      london = nowUtc;
    }

    return {
      'WIB': nowUtc.add(const Duration(hours: 7)),
      'WITA': nowUtc.add(const Duration(hours: 8)),
      'WIT': nowUtc.add(const Duration(hours: 9)),
      'London': london,
    };
  }
}
