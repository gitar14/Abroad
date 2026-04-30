import 'package:dio/dio.dart';

class AiAdvisorService {
  AiAdvisorService([Dio? dio])
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 12),
                receiveTimeout: const Duration(seconds: 20),
              ),
            );

  static const _apiKey = String.fromEnvironment('OPENAI_API_KEY');
  final Dio _dio;

  Future<String> ask(String message) async {
    if (_apiKey.isEmpty) {
      return _fallbackAnswer(message);
    }

    try {
      final response = await _dio.post(
        'https://api.openai.com/v1/chat/completions',
        options: Options(headers: {'Authorization': 'Bearer $_apiKey'}),
        data: {
          'model': 'gpt-4o-mini',
          'messages': [
            {
              'role': 'system',
              'content':
                  'You are Lexie, a concise study abroad advisor for Indonesian students. Help with country choice, majors, IELTS/TOEFL, scholarships, visas, and living costs.',
            },
            {'role': 'user', 'content': message},
          ],
          'temperature': 0.6,
        },
      );
      return response.data['choices'][0]['message']['content'] as String;
    } catch (_) {
      return _fallbackAnswer(message);
    }
  }

  Future<String> writingFeedback(String essay) async {
    if (essay.trim().length < 40) {
      return 'Write at least 40 characters so Lexie can give useful feedback.';
    }
    return ask('Give simple IELTS writing feedback for this essay: $essay');
  }

  String _fallbackAnswer(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('ielts') || lower.contains('toefl')) {
      return 'Start with a diagnostic test, practice timed reading/listening daily, keep a vocabulary notebook, and review mistakes after each mock test.';
    }
    if (lower.contains('budget') ||
        lower.contains('100 juta') ||
        lower.contains('biaya')) {
      return 'For a tighter budget, compare Malaysia, Taiwan, Poland, Germany, and Turkey. Look for tuition waivers, campus housing, and scholarships before choosing.';
    }
    if (lower.contains('jurusan')) {
      return 'Pick a major by matching your strongest subjects, job target, portfolio, and scholarship availability. Shortlist 5 campuses with clear admission requirements.';
    }
    return 'Build your plan in this order: choose country and major, check admission requirements, prepare English test, list scholarships, then prepare visa and budget documents.';
  }
}
