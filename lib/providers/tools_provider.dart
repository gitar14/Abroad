import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api/ai_advisor_service.dart';
import '../services/api/grammar_quiz_service.dart';
import '../services/api/scholarship_service.dart';
import '../services/api/study_tools_service.dart';

final studyToolsServiceProvider = Provider<StudyToolsService>((ref) {
  return StudyToolsService();
});

final aiAdvisorServiceProvider = Provider<AiAdvisorService>((ref) {
  return AiAdvisorService();
});

final scholarshipServiceProvider = Provider<ScholarshipService>((ref) {
  return ScholarshipService();
});

final grammarQuizServiceProvider = Provider<GrammarQuizService>((ref) {
  return GrammarQuizService();
});
