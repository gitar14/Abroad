import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../local/token_storage.dart';

class AiAdvisorService {
  AiAdvisorService({
    Dio? dio,
    TokenStorage? tokenStorage,
    String? baseUrl,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 12),
                receiveTimeout: const Duration(seconds: 25),
                sendTimeout: const Duration(seconds: 12),
              ),
            ),
        _tokenStorage = tokenStorage ?? TokenStorage(),
        _configuredBaseUrl = _normalizeBaseUrl(
          baseUrl ??
              (_dartDefinedBaseUrl.isNotEmpty
                  ? _dartDefinedBaseUrl
                  : _defaultBaseUrl()),
        );

  static const _directOpenAiKey = String.fromEnvironment('OPENAI_API_KEY');
  static const _dartDefinedBaseUrl = String.fromEnvironment('API_BASE_URL');

  final Dio _dio;
  final TokenStorage _tokenStorage;
  final String _configuredBaseUrl;

  String get baseUrl => _configuredBaseUrl;

  Future<String> ask(
    String message, {
    List<Map<String, String>> history = const [],
  }) async {
    final cleanMessage = message.trim();
    if (cleanMessage.isEmpty) {
      return 'Type your question first, for example: "Which countries fit a 100 million IDR budget?"';
    }

    final chatHistory = _recentHistory(history);
    final messages = _openAiMessages(cleanMessage, chatHistory);

    if (_hasUsableDirectOpenAiKey) {
      return _askOpenAiDirect(cleanMessage, messages);
    }

    return _askThroughBackend(cleanMessage, chatHistory);
  }

  Future<String> writingFeedback(String essay) async {
    if (essay.trim().length < 40) {
      return 'Write at least 40 characters so Lexie can give useful feedback.';
    }
    return ask(
      'Give specific IELTS Writing feedback for this essay. Review task response, coherence, grammar, vocabulary, then give 3 improvement priorities: $essay',
    );
  }

  bool get _hasUsableDirectOpenAiKey {
    final key = _directOpenAiKey.trim();
    if (key.isEmpty) return false;
    final lower = key.toLowerCase();
    return !lower.contains('isi_openai') &&
        !lower.contains('paste') &&
        !lower.contains('your_openai') &&
        !lower.contains('replace');
  }

  Future<String> _askThroughBackend(
    String message,
    List<Map<String, String>> history,
  ) async {
    final token = await _tokenStorage.getToken();

    if (token == null || token.isEmpty) {
      return 'Your login session was not found. Please sign in again so Lexie can use the AI advisor.\n\n${_fallbackAnswer(message)}';
    }

    try {
      final response = await _dio.post(
        '$baseUrl/ai/chat',
        data: {
          'message': message,
          'history': history,
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      final data = _asMap(response.data);
      final answer = _asMap(data['data'])['answer'];
      if (answer is String && answer.trim().isNotEmpty) {
        return answer.trim();
      }

      return 'The AI backend did not return a valid answer.\n\n${_fallbackAnswer(message)}';
    } on DioException catch (error) {
      return _backendErrorAnswer(error, message);
    } catch (_) {
      return 'Something went wrong while reading the AI response.\n\n${_fallbackAnswer(message)}';
    }
  }

  Future<String> _askOpenAiDirect(
    String message,
    List<Map<String, String>> messages,
  ) async {
    try {
      final response = await _dio.post(
        'https://api.openai.com/v1/chat/completions',
        options: Options(
          headers: {
            'Authorization': 'Bearer $_directOpenAiKey',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'model': 'gpt-4o-mini',
          'messages': messages,
          'temperature': 0.7,
          'max_tokens': 700,
        },
      );

      final choices = response.data['choices'];
      if (choices is List && choices.isNotEmpty) {
        final messageData = choices.first['message'];
        if (messageData is Map && messageData['content'] is String) {
          final content = (messageData['content'] as String).trim();
          if (content.isNotEmpty) return content;
        }
      }

      return 'OpenAI returned an empty answer.\n\n${_fallbackAnswer(message)}';
    } on DioException catch (error) {
      return _openAiErrorAnswer(error, message);
    } catch (_) {
      return 'Something went wrong while reading the OpenAI response.\n\n${_fallbackAnswer(message)}';
    }
  }

  List<Map<String, String>> _recentHistory(List<Map<String, String>> history) {
    final cleaned = history
        .where(
          (item) =>
              (item['message'] ?? '').trim().isNotEmpty &&
              (item['role'] == 'user' || item['role'] == 'ai'),
        )
        .map(
          (item) => {
            'role': item['role'] == 'ai' ? 'ai' : 'user',
            'message': item['message']!.trim(),
          },
        )
        .toList();

    if (cleaned.length <= 12) return cleaned;
    return cleaned.sublist(cleaned.length - 12);
  }

  List<Map<String, String>> _openAiMessages(
    String message,
    List<Map<String, String>> history,
  ) {
    return [
      {
        'role': 'system',
        'content': _systemPrompt,
      },
      ...history.map(
        (item) => {
          'role': item['role'] == 'ai' ? 'assistant' : 'user',
          'content': item['message'] ?? '',
        },
      ),
      {'role': 'user', 'content': message},
    ];
  }

  String _backendErrorAnswer(DioException error, String message) {
    final status = error.response?.statusCode;

    if (status == 401) {
      return 'Your login session has expired or the token is invalid. Please sign in again, then ask Lexie once more.';
    }
    return _fallbackAnswer(message);
  }

  String _openAiErrorAnswer(DioException error, String message) {
    return _fallbackAnswer(message);
  }

  String _fallbackAnswer(String message) {
    final lower = message.toLowerCase();
    final budget = RegExp(r'(\d+)\s*(juta|jt|million|m)').firstMatch(lower);

    if (lower.contains('chevening')) {
      return 'Chevening is a fully funded UK Government scholarship for a 1-year master degree in the United Kingdom. It usually covers tuition, a monthly living allowance, travel costs, and access to the Chevening global network. Prepare strong leadership examples, a clear career plan, 2 reference letters, 3 eligible UK master choices, and essays that connect your goals with impact after graduation.';
    }
    if (lower.contains('fulbright')) {
      return 'Fulbright is a highly competitive scholarship for study or research in the United States. It values academic readiness, leadership, contribution potential, and a clear post-study impact plan. Prepare an academic CV, study objective, personal statement, recommendation letters, transcripts, and English test scores required by your target program.';
    }
    if (lower.contains('erasmus')) {
      return 'Erasmus+ supports study opportunities in Europe, including joint master programs across multiple universities. Its advantage is international mobility and multi-country learning. Check the program consortium, language requirements, academic documents, motivation letter rules, and whether the scholarship covers tuition, travel, and living allowance.';
    }
    if (lower.contains('mext')) {
      return 'MEXT is a Japanese Government scholarship. It is suitable for students interested in Japan, especially research student, master, or doctoral tracks. Focus on your university/lab choice, research proposal, potential supervisor, embassy documents, and the selection timeline because the process can be long.';
    }
    if (lower.contains('lpdp')) {
      return 'LPDP is an Indonesian scholarship for postgraduate study, including overseas universities. It evaluates contribution to Indonesia, academic readiness, leadership, and study planning. Prepare an LoA if available, contribution essay, study plan, language certificate, and complete administrative documents.';
    }
    if (lower.contains('visa')) {
      return 'For a student visa, start with a valid passport, LoA/CAS or acceptance letter, proof of funds, accommodation proof, insurance, and English test evidence if required. A safe timeline is to prepare documents 3 months before intake, book biometrics after the acceptance document is issued, and verify the latest rules on the official immigration website.';
    }
    if (lower.contains('scholarship') ||
        lower.contains('beasiswa') ||
        lower.contains('fully funded')) {
      return 'A strong scholarship strategy is to shortlist 5-8 programs, check eligibility carefully, then prepare an academic CV, specific motivation letter, transcripts, recommendation letters, and IELTS/TOEFL evidence. Prioritize the closest deadlines and programs that best match your profile.';
    }
    if (lower.contains('ielts') || lower.contains('toefl')) {
      return 'For IELTS/TOEFL, start with a diagnostic test. A 4-week plan: 20 minutes of vocabulary daily, 3 reading passages per week, 2 listening sets per week, 1 writing task with feedback, and 1 mock test every weekend. Reviewing mistakes matters more than doing many questions.';
    }
    if (lower.contains('budget') ||
        lower.contains('biaya') ||
        lower.contains('uang')) {
      final budgetText = budget == null
          ? 'a limited budget'
          : 'a budget around ${budget.group(1)} ${budget.group(2)}';
      return 'With $budgetText, realistic options often include Malaysia, Taiwan, Turkey, Poland, or Germany with tuition waiver options. Compare tuition, city living cost, part-time work rules, and scholarship availability. Avoid expensive cities such as London or Sydney unless your funding is strong.';
    }
    if (lower.contains('jurusan') ||
        lower.contains('major') ||
        lower.contains('program')) {
      return 'Choose a major by matching your strongest skills, career target, and realistic admission requirements. Build a 5-university shortlist: 2 ambitious, 2 realistic, and 1 safe option. For each university, check core modules, IELTS/GPA requirements, portfolio needs, and scholarship opportunities.';
    }
    if (lower.contains('negara') ||
        lower.contains('country') ||
        lower.contains('kuliah dimana')) {
      return 'To choose a country, compare living cost, language of instruction, visa and post-study work rules, program quality, and scholarship access. Affordable and close: Malaysia or Taiwan. Strong research options: Germany, Japan, or Korea. Global network: UK, Australia, or US, but they need stronger funding.';
    }
    if (lower.contains('motivation letter') ||
        lower.contains('essay') ||
        lower.contains('personal statement') ||
        lower.contains('cv')) {
      return 'Strong application documents must be specific: explain your academic reason, relevant experience, why the program/university fits, and your contribution plan after graduation. Avoid generic claims; mention relevant modules, labs, faculty, projects, or program structure.';
    }
    if (lower.contains('deadline') ||
        lower.contains('timeline') ||
        lower.contains('kapan')) {
      return 'A safe timeline: 12 months before intake choose country and universities, 9 months prepare IELTS/TOEFL, 6 months finalize documents and recommendation letters, 4 months submit scholarship/university applications, and 3 months handle visa and accommodation. Always verify each official deadline.';
    }

    return 'I can help, but I need a bit more context to make the recommendation precise. Tell me your target country, major, budget, IELTS/TOEFL target, GPA, and intake. From there, Lexie can help you choose realistic countries, universities, scholarships, and application steps.';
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

const _systemPrompt = '''
You are Lexie, the AI study abroad advisor inside Study Abroad Companion.
The user is usually an Indonesian student preparing for overseas study.

Rules:
- Always answer in English, even when the user asks in Indonesian.
- Do not give the same generic answer for different questions.
- Use the user's exact details: budget, country, major, GPA, IELTS/TOEFL target, deadline, or intake.
- If details are missing, give a useful first answer, then ask only the most important follow-up question.
- Keep it practical: recommendation first, then 3-6 clear next steps.
- For country recommendations, compare tuition, living cost, scholarship access, visa/work rules, and English requirement.
- For scholarships, cover eligibility, documents, deadline strategy, and application risks.
- For IELTS/TOEFL, give a study plan, target score strategy, and practice method.
- For visas or official requirements, remind the user to verify with the university, scholarship provider, or embassy website.
''';
