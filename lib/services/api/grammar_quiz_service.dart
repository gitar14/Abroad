import '../../models/grammar_question.dart';
import '../local/database_helper.dart';

class GrammarQuizService {
  GrammarQuizService([DatabaseHelper? databaseHelper])
      : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _databaseHelper;

  Future<List<GrammarQuestion>> fetchQuestions({int limit = 10}) {
    return _databaseHelper.getGrammarQuestions(limit: limit);
  }
}
