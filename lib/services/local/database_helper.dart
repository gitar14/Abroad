import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../models/grammar_question.dart';
import '../../models/university.dart';

enum BookmarkInsertStatus { inserted, duplicate }

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'study_abroad_companion.db';
  static const _dbVersion = 4;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await _createTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('DROP TABLE IF EXISTS bookmark_university');
          await _createTables(db);
        }
        if (oldVersion < 3) {
          await _migrateBookmarkTable(db);
          await _createTables(db);
        }
        if (oldVersion < 4) {
          await _createTables(db);
        }
      },
      onOpen: (db) async {
        await _migrateBookmarkTable(db);
        await _createTables(db);
      },
    );
  }

  Future<void> _migrateBookmarkTable(Database db) async {
    final info = await db.rawQuery('PRAGMA table_info(bookmark_university)');
    if (info.isEmpty) return;
    final columns = info.map((row) => row['name']).whereType<String>().toSet();
    if (columns.contains('university_name') && columns.contains('website')) {
      return;
    }

    await db.execute(
        'ALTER TABLE bookmark_university RENAME TO bookmark_university_old');
    await db.execute('''
      CREATE TABLE bookmark_university (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        university_name TEXT NOT NULL,
        country TEXT NOT NULL,
        website TEXT,
        UNIQUE(university_name, country)
      )
    ''');
    await db.execute('''
      INSERT OR IGNORE INTO bookmark_university (university_name, country, website)
      SELECT name, country, web_page FROM bookmark_university_old
    ''');
    await db.execute('DROP TABLE bookmark_university_old');
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS bookmark_university (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        university_name TEXT NOT NULL,
        country TEXT NOT NULL,
        website TEXT,
        UNIQUE(university_name, country)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS cached_universities (
        name TEXT NOT NULL,
        country TEXT NOT NULL,
        website TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS quiz_progress (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        reading_score INTEGER NOT NULL DEFAULT 0,
        listening_score INTEGER NOT NULL DEFAULT 0,
        writing_score INTEGER NOT NULL DEFAULT 0,
        speaking_score INTEGER NOT NULL DEFAULT 0,
        total_points INTEGER NOT NULL DEFAULT 0,
        streak_day INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS chat_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        message TEXT NOT NULL,
        role TEXT NOT NULL,
        timestamp TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS grammar_questions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        prompt TEXT NOT NULL,
        option_a TEXT NOT NULL,
        option_b TEXT NOT NULL,
        option_c TEXT NOT NULL,
        option_d TEXT NOT NULL,
        correct_index INTEGER NOT NULL,
        topic TEXT NOT NULL,
        level TEXT NOT NULL,
        explanation TEXT NOT NULL,
        tip TEXT NOT NULL
      )
    ''');

    await db.insert(
      'quiz_progress',
      {'id': 1},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    await _seedGrammarQuestions(db);
  }

  Future<void> _seedGrammarQuestions(Database db) async {
    final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM grammar_questions'),
        ) ??
        0;
    if (count >= _grammarSeed.length) return;

    await db.delete('grammar_questions');
    final batch = db.batch();
    for (final question in _grammarSeed) {
      batch.insert('grammar_questions', {
        'prompt': question.prompt,
        'option_a': question.options[0],
        'option_b': question.options[1],
        'option_c': question.options[2],
        'option_d': question.options[3],
        'correct_index': question.correctIndex,
        'topic': question.topic,
        'level': question.level,
        'explanation': question.explanation,
        'tip': question.tip,
      });
    }
    await batch.commit(noResult: true);
  }

  Future<BookmarkInsertStatus> insertBookmarkedUniversity(
      University university) async {
    final db = await database;
    final result = await db.insert(
      'bookmark_university',
      {
        'university_name': university.name,
        'country': university.country,
        'website':
            university.webPages.isNotEmpty ? university.webPages.first : null,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    if (result == 0) return BookmarkInsertStatus.duplicate;
    return BookmarkInsertStatus.inserted;
  }

  Future<void> clearCachedUniversities() async {
    final db = await database;
    await db.delete('cached_universities');
  }

  Future<void> cacheUniversities(List<University> universities) async {
    final db = await database;
    final batch = db.batch();
    for (final university in universities) {
      batch.insert('cached_universities', {
        'name': university.name,
        'country': university.country,
        'website':
            university.webPages.isNotEmpty ? university.webPages.first : null,
      });
    }
    await batch.commit(noResult: true);
  }

  Future<List<University>> getCachedUniversities() async {
    final db = await database;
    final rows = await db.query('cached_universities');
    return rows
        .map(
          (row) => University(
            name: row['name'] as String? ?? 'Unknown University',
            country: row['country'] as String? ?? 'Unknown Country',
            webPages: [
              if ((row['website'] as String?) != null &&
                  (row['website'] as String).isNotEmpty)
                row['website'] as String,
            ],
          ),
        )
        .toList();
  }

  Future<Map<String, int>> getQuizProgress() async {
    final db = await database;
    final rows = await db.query('quiz_progress', where: 'id = 1', limit: 1);
    if (rows.isEmpty) {
      return {
        'reading_score': 0,
        'listening_score': 0,
        'writing_score': 0,
        'speaking_score': 0,
        'total_points': 0,
        'streak_day': 0,
      };
    }
    return rows.first.map((key, value) => MapEntry(key, (value as int?) ?? 0));
  }

  Future<void> saveSkillScore(String column, int score, int points) async {
    const allowedColumns = {
      'reading_score',
      'listening_score',
      'writing_score',
      'speaking_score',
    };
    if (!allowedColumns.contains(column)) {
      throw ArgumentError.value(column, 'column', 'Unsupported score column');
    }

    final db = await database;
    final progress = await getQuizProgress();
    final currentScore = progress[column] ?? 0;
    final currentPoints = progress['total_points'] ?? 0;
    final currentStreak = progress['streak_day'] ?? 0;
    await db.update(
      'quiz_progress',
      {
        column: score > currentScore ? score : currentScore,
        'total_points': currentPoints + points,
        'streak_day': currentStreak == 0 ? 1 : currentStreak,
      },
      where: 'id = 1',
    );
  }

  Future<void> insertChatMessage(
      {required String message, required String role}) async {
    final db = await database;
    await db.insert('chat_history', {
      'message': message,
      'role': role,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, String>>> getChatHistory() async {
    final db = await database;
    final rows = await db.query('chat_history', orderBy: 'id ASC', limit: 50);
    return rows
        .map(
          (row) => {
            'message': row['message'] as String? ?? '',
            'role': row['role'] as String? ?? 'ai',
            'timestamp': row['timestamp'] as String? ?? '',
          },
        )
        .toList();
  }

  Future<List<GrammarQuestion>> getGrammarQuestions({int limit = 10}) async {
    final db = await database;
    final rows = await db.query(
      'grammar_questions',
      orderBy: 'RANDOM()',
      limit: limit,
    );
    return rows
        .map(
          (row) => GrammarQuestion(
            prompt: row['prompt'] as String,
            options: [
              row['option_a'] as String,
              row['option_b'] as String,
              row['option_c'] as String,
              row['option_d'] as String,
            ],
            correctIndex: row['correct_index'] as int,
            topic: row['topic'] as String,
            level: row['level'] as String,
            explanation: row['explanation'] as String,
            tip: row['tip'] as String,
          ),
        )
        .toList();
  }
}

const _grammarSeed = [
  GrammarQuestion(
    prompt: 'Choose the correct form: "She _____ to the store yesterday."',
    options: ['go', 'goes', 'went', 'gone'],
    correctIndex: 2,
    topic: 'Verb Tense',
    level: 'Intermediate',
    explanation:
        '"Yesterday" signals simple past, so the correct verb is "went".',
    tip: 'Look for time markers like yesterday, last week, or in 2020.',
  ),
  GrammarQuestion(
    prompt: 'Choose the correct form: "If it rains, we _____ at home."',
    options: ['stayed', 'will stay', 'staying', 'would stayed'],
    correctIndex: 1,
    topic: 'Conditionals',
    level: 'Intermediate',
    explanation:
        'The first conditional uses if + present simple, then will + base verb.',
    tip: 'For real future possibilities, use will in the result clause.',
  ),
  GrammarQuestion(
    prompt: 'Neither of the scholarship essays _____ complete.',
    options: ['are', 'is', 'were', 'be'],
    correctIndex: 1,
    topic: 'Subject-Verb Agreement',
    level: 'Intermediate',
    explanation:
        'Neither is treated as singular in formal grammar, so use "is".',
    tip: 'Either and neither usually take singular verbs.',
  ),
  GrammarQuestion(
    prompt: 'I am interested _____ studying in Japan.',
    options: ['on', 'at', 'in', 'for'],
    correctIndex: 2,
    topic: 'Prepositions',
    level: 'Beginner',
    explanation: 'The phrase is "interested in" followed by a noun or gerund.',
    tip: 'Memorize adjective-preposition pairs.',
  ),
  GrammarQuestion(
    prompt: 'By next July, I _____ my IELTS preparation.',
    options: ['finish', 'finished', 'will have finished', 'am finish'],
    correctIndex: 2,
    topic: 'Future Perfect',
    level: 'Advanced',
    explanation:
        'Use future perfect for an action completed before a future time.',
    tip: 'By + future time often points to will have + past participle.',
  ),
  GrammarQuestion(
    prompt: 'The university requires applicants _____ submit transcripts.',
    options: ['to', 'for', 'by', 'with'],
    correctIndex: 0,
    topic: 'Verb Pattern',
    level: 'Intermediate',
    explanation: 'Require someone to do something uses "to" + base verb.',
    tip: 'After require + object, use to-infinitive.',
  ),
  GrammarQuestion(
    prompt: 'My advisor suggested that I _____ earlier.',
    options: ['applies', 'apply', 'applied', 'applying'],
    correctIndex: 1,
    topic: 'Subjunctive',
    level: 'Advanced',
    explanation:
        'After suggested that, formal English uses the base verb: "I apply".',
    tip: 'Suggest/recommend/insist + that often uses base verb.',
  ),
  GrammarQuestion(
    prompt: 'This is the campus _____ I visited last month.',
    options: ['who', 'where', 'which', 'whose'],
    correctIndex: 2,
    topic: 'Relative Clause',
    level: 'Intermediate',
    explanation:
        'Campus is a thing/place as object of visited, so "which" works.',
    tip: 'Use which/that for things and who for people.',
  ),
  GrammarQuestion(
    prompt: 'The cost of living in London is _____ than in Bandung.',
    options: ['expensive', 'more expensive', 'most expensive', 'as expensive'],
    correctIndex: 1,
    topic: 'Comparatives',
    level: 'Beginner',
    explanation: 'Use more + adjective + than for comparisons.',
    tip: 'The word "than" usually signals comparative form.',
  ),
  GrammarQuestion(
    prompt: 'I have been preparing my visa documents _____ two weeks.',
    options: ['since', 'for', 'during', 'until'],
    correctIndex: 1,
    topic: 'Present Perfect Continuous',
    level: 'Intermediate',
    explanation: 'Use "for" with a duration such as two weeks.',
    tip: 'Use for + duration, since + starting point.',
  ),
  GrammarQuestion(
    prompt: 'The scholarship application must _____ before the deadline.',
    options: ['submit', 'submitted', 'be submitted', 'submitting'],
    correctIndex: 2,
    topic: 'Passive Voice',
    level: 'Intermediate',
    explanation: 'With must in passive voice, use must be + past participle.',
    tip: 'Modal passive pattern: modal + be + V3.',
  ),
  GrammarQuestion(
    prompt: 'Although the test was difficult, she _____ a high score.',
    options: ['achieve', 'achieved', 'achieves', 'was achieve'],
    correctIndex: 1,
    topic: 'Past Tense',
    level: 'Beginner',
    explanation: 'The sentence refers to a past event, so use achieved.',
    tip: 'Keep tense consistent within a past narrative.',
  ),
  GrammarQuestion(
    prompt: 'You _____ bring original documents to the embassy interview.',
    options: ['should', 'are', 'did', 'were'],
    correctIndex: 0,
    topic: 'Modals',
    level: 'Beginner',
    explanation: 'Should gives advice or recommendation.',
    tip: 'Use should for practical advice.',
  ),
  GrammarQuestion(
    prompt: 'The students _____ received offers will attend orientation.',
    options: ['which', 'whose', 'who', 'where'],
    correctIndex: 2,
    topic: 'Relative Pronouns',
    level: 'Intermediate',
    explanation: 'Students are people, so use "who".',
    tip: 'Use who for people.',
  ),
  GrammarQuestion(
    prompt: 'If I had known the deadline, I _____ earlier.',
    options: ['apply', 'will apply', 'would have applied', 'am applying'],
    correctIndex: 2,
    topic: 'Third Conditional',
    level: 'Advanced',
    explanation: 'Use would have + V3 for unreal past results.',
    tip: 'Had + V3 in the if-clause points to third conditional.',
  ),
  GrammarQuestion(
    prompt: 'She speaks English _____ confidently than before.',
    options: ['much', 'more', 'most', 'many'],
    correctIndex: 1,
    topic: 'Comparative Adverbs',
    level: 'Intermediate',
    explanation: 'Confidently is an adverb, so use more confidently.',
    tip: 'Use more with longer adverbs ending in -ly.',
  ),
  GrammarQuestion(
    prompt: 'The documents _____ on the table belong to the applicant.',
    options: ['lay', 'lying', 'lies', 'lain'],
    correctIndex: 1,
    topic: 'Participles',
    level: 'Advanced',
    explanation:
        'Use the present participle "lying" to describe documents on the table.',
    tip: 'A participle can shorten a relative clause.',
  ),
  GrammarQuestion(
    prompt: 'I look forward to _____ from the admissions office.',
    options: ['hear', 'hearing', 'heard', 'be heard'],
    correctIndex: 1,
    topic: 'Gerunds',
    level: 'Intermediate',
    explanation: 'Look forward to is followed by a gerund, not an infinitive.',
    tip: 'After look forward to, use verb-ing.',
  ),
  GrammarQuestion(
    prompt: 'There _____ many reasons to study abroad.',
    options: ['is', 'are', 'was', 'be'],
    correctIndex: 1,
    topic: 'There Is / There Are',
    level: 'Beginner',
    explanation: 'Reasons is plural, so use "are".',
    tip: 'Match there is/are with the noun after it.',
  ),
  GrammarQuestion(
    prompt:
        'The university will contact you _____ your application is reviewed.',
    options: ['because', 'after', 'although', 'unless'],
    correctIndex: 1,
    topic: 'Conjunctions',
    level: 'Beginner',
    explanation: 'After shows the sequence of events.',
    tip:
        'Choose conjunctions based on relationship: time, reason, contrast, condition.',
  ),
  GrammarQuestion(
    prompt: 'My parents encouraged me _____ for scholarships.',
    options: ['apply', 'to apply', 'applying', 'applied'],
    correctIndex: 1,
    topic: 'Infinitives',
    level: 'Intermediate',
    explanation: 'Encourage someone to do something uses to + base verb.',
    tip: 'Encourage + object + to-infinitive.',
  ),
  GrammarQuestion(
    prompt: 'The IELTS score, along with transcripts, _____ required.',
    options: ['are', 'is', 'were', 'be'],
    correctIndex: 1,
    topic: 'Subject-Verb Agreement',
    level: 'Advanced',
    explanation:
        'The main subject is "score", singular. The phrase after commas does not change it.',
    tip: 'Ignore extra phrases between commas when finding the subject.',
  ),
  GrammarQuestion(
    prompt: 'She has studied English _____ she entered university.',
    options: ['for', 'during', 'since', 'while'],
    correctIndex: 2,
    topic: 'Present Perfect',
    level: 'Intermediate',
    explanation: 'Use since with a starting point in time.',
    tip: 'Since marks when an action started.',
  ),
  GrammarQuestion(
    prompt: 'The essay was so strong _____ it impressed the committee.',
    options: ['that', 'than', 'because', 'if'],
    correctIndex: 0,
    topic: 'Result Clauses',
    level: 'Intermediate',
    explanation: 'So + adjective + that expresses result.',
    tip: 'Use so...that to show consequence.',
  ),
  GrammarQuestion(
    prompt: 'Applicants are advised _____ the official website regularly.',
    options: ['check', 'to check', 'checking', 'checked'],
    correctIndex: 1,
    topic: 'Passive Advice',
    level: 'Intermediate',
    explanation: 'Be advised is followed by to + base verb.',
    tip: 'Advised/recommended/required often take infinitives.',
  ),
];
