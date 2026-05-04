import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../models/article.dart';
import '../../models/grammar_question.dart';
import '../../models/scholarship.dart';
import '../../models/university.dart';

enum BookmarkInsertStatus { inserted, duplicate }

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'study_abroad_companion.db';
  static const _dbVersion = 6;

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
        if (oldVersion < 5) {
          await _seedGrammarQuestions(db);
        }
        if (oldVersion < 6) {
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

    await db.execute('''
      CREATE TABLE IF NOT EXISTS scholarships (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        provider TEXT NOT NULL,
        country TEXT NOT NULL,
        level TEXT NOT NULL,
        status TEXT NOT NULL,
        deadline_label TEXT NOT NULL,
        summary TEXT NOT NULL,
        url TEXT NOT NULL,
        hero_image_asset TEXT,
        location_name TEXT NOT NULL,
        location_country TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        about TEXT NOT NULL,
        funding_label TEXT NOT NULL,
        scope_label TEXT NOT NULL,
        requirements TEXT NOT NULL,
        important_dates TEXT NOT NULL,
        completion_time TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS study_articles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL UNIQUE,
        category TEXT NOT NULL,
        author TEXT NOT NULL,
        date_label TEXT NOT NULL,
        summary TEXT NOT NULL,
        image_asset TEXT NOT NULL,
        content TEXT NOT NULL
      )
    ''');

    await db.insert(
      'quiz_progress',
      {'id': 1},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    await _seedGrammarQuestions(db);
    await _seedScholarships(db);
    await _seedArticles(db);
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

  Future<List<Scholarship>> searchScholarships({
    required String query,
    required String country,
    required String level,
    String deadline = 'Any',
  }) async {
    final db = await database;
    await _createTables(db);
    final rows = await db.query('scholarships', orderBy: 'name ASC');
    final tokens = query
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .toList();
    return rows.map(Scholarship.fromMap).where((item) {
      final searchable = [
        item.name,
        item.provider,
        item.summary,
        item.country,
        item.locationName,
        item.locationCountry,
        item.level,
        item.fundingLabel,
        item.scopeLabel,
      ].join(' ').toLowerCase();
      final queryOk =
          tokens.isEmpty || tokens.every((token) => searchable.contains(token));
      final countryOk = country == 'Any' ||
          _countryMatches(item.country, country) ||
          _countryMatches(item.locationCountry, country);
      final levelOk = level == 'Any' || _levelMatches(item.level, level);
      final deadlineOk = deadline == 'Any' ||
          (deadline == 'Open only' && item.status.toLowerCase() == 'open');
      return queryOk && countryOk && levelOk && deadlineOk;
    }).toList();
  }

  bool _countryMatches(String value, String filter) {
    final normalizedValue = _normalizeCountry(value);
    final normalizedFilter = _normalizeCountry(filter);
    return normalizedValue.contains(normalizedFilter) ||
        normalizedFilter.contains(normalizedValue);
  }

  String _normalizeCountry(String value) {
    final lower = value.toLowerCase().trim();
    const aliases = {
      'uk': 'united kingdom',
      'great britain': 'united kingdom',
      'usa': 'united states',
      'us': 'united states',
      'america': 'united states',
      'korea': 'south korea',
      'new zealand': 'new zealand',
    };
    return aliases[lower] ?? lower;
  }

  bool _levelMatches(String value, String filter) {
    final normalizedValue = value.toLowerCase();
    final normalizedFilter = filter.toLowerCase();
    if (normalizedValue.contains(normalizedFilter)) return true;
    if (normalizedFilter == 'master') {
      return normalizedValue.contains('graduate') ||
          normalizedValue.contains('postgraduate');
    }
    if (normalizedFilter == 'postgraduate') {
      return normalizedValue.contains('master') ||
          normalizedValue.contains('graduate') ||
          normalizedValue.contains('phd');
    }
    return false;
  }

  Future<List<StudyArticle>> getArticles({int limit = 10}) async {
    final db = await database;
    await _createTables(db);
    final rows = await db.query(
      'study_articles',
      orderBy: 'id ASC',
      limit: limit,
    );
    return rows.map(StudyArticle.fromMap).toList();
  }

  Future<void> _seedScholarships(Database db) async {
    final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM scholarships'),
        ) ??
        0;
    if (count >= _scholarshipSeed.length) return;

    await db.delete('scholarships');
    final batch = db.batch();
    for (final item in _scholarshipSeed) {
      batch.insert('scholarships', _scholarshipToMap(item));
    }
    await batch.commit(noResult: true);
  }

  Future<void> _seedArticles(Database db) async {
    final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM study_articles'),
        ) ??
        0;
    if (count >= _articleSeed.length) return;

    await db.delete('study_articles');
    final batch = db.batch();
    for (final article in _articleSeed) {
      batch.insert('study_articles', {
        'title': article.title,
        'category': article.category,
        'author': article.author,
        'date_label': article.dateLabel,
        'summary': article.summary,
        'image_asset': article.imageAsset,
        'content': article.content,
      });
    }
    await batch.commit(noResult: true);
  }

  Map<String, Object?> _scholarshipToMap(Scholarship item) {
    return {
      'name': item.name,
      'provider': item.provider,
      'country': item.country,
      'level': item.level,
      'status': item.status,
      'deadline_label': item.deadlineLabel,
      'summary': item.summary,
      'url': item.url,
      'hero_image_asset': item.heroImageAsset,
      'location_name': item.locationName,
      'location_country': item.locationCountry,
      'latitude': item.latitude,
      'longitude': item.longitude,
      'about': item.about ?? item.summary,
      'funding_label': item.fundingLabel,
      'scope_label': item.scopeLabel,
      'requirements': item.requirements
          .map((req) => '${req.title}::${req.detail}')
          .join('||'),
      'important_dates': item.importantDates.entries
          .map((e) => '${e.key}::${e.value}')
          .join('||'),
      'completion_time': item.completionTime,
    };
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
  GrammarQuestion(
    prompt: 'The admissions officer asked whether I _____ my portfolio.',
    options: ['submit', 'had submitted', 'submitting', 'will submitted'],
    correctIndex: 1,
    topic: 'Reported Speech',
    level: 'Advanced',
    explanation:
        'Reported questions often shift the tense back, so "had submitted" fits.',
    tip: 'After asked whether, use statement word order, not question order.',
  ),
  GrammarQuestion(
    prompt: 'Each applicant must upload _____ own passport scan.',
    options: ['their', 'there', 'they', 'them'],
    correctIndex: 0,
    topic: 'Pronouns',
    level: 'Intermediate',
    explanation:
        'Singular they/their is commonly used when gender is not specified.',
    tip: 'Use their for possession: their passport, their documents.',
  ),
  GrammarQuestion(
    prompt: 'The deadline was extended, _____ gave us more time to revise.',
    options: ['who', 'which', 'where', 'whose'],
    correctIndex: 1,
    topic: 'Relative Clauses',
    level: 'Advanced',
    explanation:
        '"Which" can refer to the whole previous clause: the deadline was extended.',
    tip: 'Use which after a comma to refer to a whole idea.',
  ),
  GrammarQuestion(
    prompt: 'I need to have my documents _____ before the interview.',
    options: ['translate', 'translated', 'translating', 'to translate'],
    correctIndex: 1,
    topic: 'Causative Form',
    level: 'Advanced',
    explanation: 'Have something done uses have + object + past participle.',
    tip: 'Use causative form when someone else does the service for you.',
  ),
  GrammarQuestion(
    prompt: 'The scholarship covers tuition as well _____ living expenses.',
    options: ['as', 'than', 'like', 'so'],
    correctIndex: 0,
    topic: 'Fixed Expression',
    level: 'Intermediate',
    explanation: 'The fixed phrase is "as well as".',
    tip: 'Learn common academic phrases as chunks.',
  ),
  GrammarQuestion(
    prompt: 'If my visa _____ approved, I will book my flight.',
    options: ['is', 'was', 'were', 'be'],
    correctIndex: 0,
    topic: 'First Conditional',
    level: 'Beginner',
    explanation:
        'Use present simple in the if-clause for a real future possibility.',
    tip: 'First conditional: if + present, will + base verb.',
  ),
  GrammarQuestion(
    prompt: 'The committee is looking for candidates _____ can lead change.',
    options: ['which', 'who', 'where', 'when'],
    correctIndex: 1,
    topic: 'Relative Pronouns',
    level: 'Beginner',
    explanation: 'Candidates are people, so use "who".',
    tip: 'Use who for people and which for things.',
  ),
  GrammarQuestion(
    prompt: 'My statement of purpose needs _____ more specific.',
    options: ['be', 'being', 'to be', 'been'],
    correctIndex: 2,
    topic: 'Verb Patterns',
    level: 'Intermediate',
    explanation: 'Need can be followed by to + base verb.',
    tip: 'Need + to + verb is used for necessity.',
  ),
  GrammarQuestion(
    prompt: 'The professor recommended _____ a research proposal early.',
    options: ['draft', 'drafting', 'to drafting', 'drafted'],
    correctIndex: 1,
    topic: 'Gerunds',
    level: 'Intermediate',
    explanation: 'Recommend is commonly followed by a gerund.',
    tip: 'After recommend, consider using verb-ing.',
  ),
  GrammarQuestion(
    prompt:
        'Only after submitting the form _____ receive a confirmation email.',
    options: ['you will', 'will you', 'you did', 'did you will'],
    correctIndex: 1,
    topic: 'Inversion',
    level: 'Advanced',
    explanation:
        'Negative or limiting adverbials like "Only after" can trigger inversion.',
    tip: 'After only + time phrase at the start, use auxiliary before subject.',
  ),
  GrammarQuestion(
    prompt: 'The offer letter _____ by the university last Friday.',
    options: ['sent', 'was sent', 'has send', 'is sending'],
    correctIndex: 1,
    topic: 'Passive Voice',
    level: 'Intermediate',
    explanation: 'The letter received the action, so use passive voice.',
    tip: 'Passive pattern: be + past participle.',
  ),
  GrammarQuestion(
    prompt: 'I would rather _____ in a dorm during my first semester.',
    options: ['to live', 'living', 'live', 'lived'],
    correctIndex: 2,
    topic: 'Preference',
    level: 'Intermediate',
    explanation: 'Would rather is followed by the base verb.',
    tip: 'Would rather + base verb expresses preference.',
  ),
  GrammarQuestion(
    prompt: 'The university, together with its partners, _____ the grant.',
    options: ['offer', 'offers', 'are offering', 'were offer'],
    correctIndex: 1,
    topic: 'Subject-Verb Agreement',
    level: 'Advanced',
    explanation:
        'The main subject is "university", so the singular verb "offers" is correct.',
    tip: 'Ignore phrases between commas when checking agreement.',
  ),
  GrammarQuestion(
    prompt: 'Before I moved abroad, I _____ never lived alone.',
    options: ['have', 'had', 'was', 'did'],
    correctIndex: 1,
    topic: 'Past Perfect',
    level: 'Intermediate',
    explanation: 'Use past perfect for an action before another past event.',
    tip: 'Past perfect often appears with before, after, or by the time.',
  ),
  GrammarQuestion(
    prompt: 'The application portal closes at midnight, _____ submit early.',
    options: ['so', 'because', 'although', 'unless'],
    correctIndex: 0,
    topic: 'Conjunctions',
    level: 'Beginner',
    explanation: 'So shows result or consequence.',
    tip: 'Use so when the second clause is a result.',
  ),
  GrammarQuestion(
    prompt: 'My IELTS certificate is valid _____ two years.',
    options: ['since', 'for', 'from', 'during'],
    correctIndex: 1,
    topic: 'Prepositions',
    level: 'Beginner',
    explanation: 'Use "for" with a duration.',
    tip: 'For + length of time, since + starting point.',
  ),
  GrammarQuestion(
    prompt: 'The scholarship is open to students _____ all nationalities.',
    options: ['of', 'for', 'with', 'by'],
    correctIndex: 0,
    topic: 'Prepositions',
    level: 'Intermediate',
    explanation: 'The phrase is "students of all nationalities".',
    tip: 'Study common noun-preposition combinations.',
  ),
  GrammarQuestion(
    prompt: 'Had I prepared earlier, I _____ less stressed now.',
    options: ['am', 'will be', 'would be', 'was'],
    correctIndex: 2,
    topic: 'Mixed Conditional',
    level: 'Advanced',
    explanation: 'A past unreal condition can have a present result: would be.',
    tip: 'Mixed conditionals connect past causes with present results.',
  ),
  GrammarQuestion(
    prompt:
        'The campus is located in a city _____ public transport is reliable.',
    options: ['who', 'which', 'where', 'whose'],
    correctIndex: 2,
    topic: 'Relative Adverbs',
    level: 'Intermediate',
    explanation: 'Use where for a place context.',
    tip: 'Where can replace in which for locations.',
  ),
  GrammarQuestion(
    prompt: 'I am not used to _____ in cold weather.',
    options: ['study', 'studying', 'studied', 'to study'],
    correctIndex: 1,
    topic: 'Gerunds',
    level: 'Intermediate',
    explanation: 'Be used to is followed by a noun or gerund.',
    tip: 'Do not confuse used to + verb with be used to + verb-ing.',
  ),
];

final _scholarshipSeed = [
  _scholarship(
    'Chevening Scholarship Program',
    'Chevening Awards',
    'UK',
    'Master',
    'Nov 2026',
    'Fully funded Master degree in the United Kingdom for future leaders.',
    'https://www.chevening.org/scholarships/',
    'London',
    'United Kingdom',
    51.5072,
    -0.1276,
    'Full Coverage',
    'International',
    'Chevening supports a one-year Master degree in the UK and builds a global network of professionals prepared to create positive change.',
    'Leadership::Clear leadership and influence examples|Academic Offer::Apply to three eligible UK Master courses|Work Experience::At least 2,800 hours of work experience',
  ),
  _scholarship(
      'Fulbright Foreign Student Program',
      'Fulbright',
      'USA',
      'Graduate',
      'Oct 15',
      'Graduate study, research, and teaching assistantship opportunities in the United States.',
      'https://foreign.fulbrightonline.org/',
      'Washington, D.C.',
      'United States',
      38.9072,
      -77.0369,
      'Full Coverage',
      'International',
      'Fulbright supports graduate study and research in the United States while strengthening mutual understanding between countries.',
      'Language Proficiency::TOEFL or IELTS depending on programme|Academic Record::Strong undergraduate transcript|Study Objective::Clear academic and cultural exchange goals'),
  _scholarship(
      'Erasmus Mundus Joint Masters',
      'European Union',
      'Europe',
      'Master',
      'Jan - Mar',
      'EU-funded international Master programmes across partner universities in Europe.',
      'https://www.eacea.ec.europa.eu/scholarships/erasmus-mundus-catalogue_en',
      'Brussels',
      'Belgium',
      50.8503,
      4.3517,
      'Full / Partial',
      'Europe + Global',
      'Erasmus Mundus Joint Masters are integrated international programmes delivered by university consortia in multiple countries.',
      'Bachelor Degree::Relevant first degree or equivalent|Motivation Letter::Programme-specific mobility fit|Language Proof::English or programme language requirement'),
  _scholarship(
      'Australia Awards Scholarship',
      'Australian Government',
      'Australia',
      'Postgraduate',
      'Apr 30',
      'Long-term development awards for study at participating Australian institutions.',
      'https://www.dfat.gov.au/people-to-people/australia-awards',
      'Canberra',
      'Australia',
      -35.2809,
      149.13,
      'Full Coverage',
      'Partner Countries',
      'Australia Awards build skills and knowledge for development impact in partner countries.',
      'Development Impact::Clear plan to contribute after study|English Proficiency::IELTS/TOEFL/PTE as required|Relevant Experience::Professional or community impact evidence'),
  _scholarship(
      'MEXT Scholarship',
      'Government of Japan',
      'Japan',
      'Undergraduate',
      'May - Jun',
      'Japanese government scholarship for undergraduate and postgraduate study in Japan.',
      'https://www.studyinjapan.go.jp/en/planning/scholarship/',
      'Tokyo',
      'Japan',
      35.6762,
      139.6503,
      'Full Coverage',
      'International',
      'MEXT supports international students through embassy and university recommendation routes.',
      'Academic Fit::Relevant major or research direction|Research Plan::Required for research routes|Selection Tests::Embassy route may include exams and interview'),
  _scholarship(
      'DAAD Scholarship',
      'DAAD',
      'Germany',
      'Master',
      'Varies',
      'Funding for international graduates pursuing study and research in Germany.',
      'https://www.daad.de/en/studying-in-germany/scholarships/',
      'Bonn',
      'Germany',
      50.7374,
      7.0982,
      'Monthly Stipend',
      'International',
      'DAAD offers scholarships for graduates, doctoral candidates, researchers, and artists in Germany.',
      'Academic Merit::Strong academic record|Language Skills::English or German proof|Motivation::Clear study or research purpose'),
  _scholarship(
      'LPDP Scholarship',
      'Ministry of Finance Indonesia',
      'Global',
      'Master',
      'Batch schedule',
      'Indonesian government scholarship for Master and Doctoral programmes.',
      'https://lpdp.kemenkeu.go.id/',
      'Jakarta',
      'Indonesia',
      -6.2088,
      106.8456,
      'Full Coverage',
      'Indonesian Citizens',
      'LPDP funds Indonesian citizens for postgraduate study with emphasis on leadership and contribution.',
      'Citizenship::Indonesian citizen|Contribution Essay::Clear plan for Indonesia|Language Score::Meet LPDP and university target'),
  _scholarship(
      'GKS Global Korea Scholarship',
      'NIIED Korea',
      'Korea',
      'Undergraduate',
      'Sep - Oct',
      'Korean government scholarship for undergraduate and graduate programmes.',
      'https://www.studyinkorea.go.kr/',
      'Seoul',
      'South Korea',
      37.5665,
      126.978,
      'Full Coverage',
      'International',
      'GKS supports international students pursuing degrees in South Korea.',
      'Academic Record::Strong GPA and transcripts|Recommendation::Academic references required|Language Advantage::TOPIK or English score can strengthen application'),
  _scholarship(
      'Gates Cambridge Scholarship',
      'Gates Cambridge Trust',
      'UK',
      'Postgraduate',
      'Dec - Jan',
      'Full-cost postgraduate scholarship at the University of Cambridge.',
      'https://www.gatescambridge.org/',
      'Cambridge',
      'United Kingdom',
      52.2053,
      0.1218,
      'Full Cost',
      'International',
      'Gates Cambridge funds outstanding applicants from outside the UK to pursue postgraduate study at Cambridge.',
      'Cambridge Admission::Apply for an eligible course|Leadership::Evidence of leadership capacity|Fit::Strong reason for Cambridge'),
  _scholarship(
      'Rhodes Scholarship',
      'Rhodes Trust',
      'UK',
      'Postgraduate',
      'Varies',
      'Prestigious postgraduate award for study at the University of Oxford.',
      'https://www.rhodeshouse.ox.ac.uk/scholarships/',
      'Oxford',
      'United Kingdom',
      51.752,
      -1.2577,
      'Full Coverage',
      'Selected Countries',
      'The Rhodes Scholarship supports exceptional students for postgraduate study at Oxford.',
      'Academic Excellence::Outstanding undergraduate record|Leadership and Service::Public-minded leadership|Oxford Course Fit::Eligible course selection'),
  _scholarship(
      'Vanier Canada Graduate Scholarship',
      'Government of Canada',
      'Canada',
      'PhD',
      'Institutional deadline',
      'Doctoral scholarship for world-class students in Canada.',
      'https://vanier.gc.ca/',
      'Ottawa',
      'Canada',
      45.4215,
      -75.6972,
      'CAD 50,000/year',
      'Doctoral',
      'Vanier CGS supports doctoral research excellence, leadership, and academic achievement.',
      'Nomination::Must be nominated by a Canadian institution|Research Excellence::Strong doctoral proposal|Leadership::Impact evidence'),
  _scholarship(
      'Swedish Institute Scholarship',
      'Swedish Institute',
      'Sweden',
      'Master',
      'Feb',
      'Scholarship for global professionals pursuing eligible Master programmes in Sweden.',
      'https://si.se/en/apply/scholarships/',
      'Stockholm',
      'Sweden',
      59.3293,
      18.0686,
      'Tuition + Living',
      'Global Professionals',
      'The Swedish Institute Scholarship supports future global leaders studying in Sweden.',
      'Work Experience::Relevant professional experience|Leadership::Work or civil society leadership|Admission::Apply through University Admissions Sweden'),
  _scholarship(
      'Chinese Government Scholarship',
      'China Scholarship Council',
      'China',
      'Undergraduate',
      'Jan - Apr',
      'Scholarships for international students at Chinese universities.',
      'https://www.campuschina.org/',
      'Beijing',
      'China',
      39.9042,
      116.4074,
      'Full / Partial',
      'International',
      'The Chinese Government Scholarship supports international students through several routes.',
      'University Choice::Select eligible Chinese universities|Health Form::Physical examination may be required|Language::Chinese or English programme proof'),
  _scholarship(
      'New Zealand Manaaki Scholarship',
      'New Zealand Government',
      'New Zealand',
      'Postgraduate',
      'Feb - Mar',
      'Scholarship to study in New Zealand and support development outcomes.',
      'https://www.nzscholarships.govt.nz/',
      'Wellington',
      'New Zealand',
      -41.2865,
      174.7762,
      'Full Coverage',
      'Eligible Countries',
      'Manaaki New Zealand Scholarships help students gain skills that support home country development.',
      'Development Relevance::Study plan linked to home country needs|Academic Entry::Meet university admission criteria|English Readiness::English score may be requested'),
  _scholarship(
      'Knight-Hennessy Scholars',
      'Stanford University',
      'USA',
      'Postgraduate',
      'Oct',
      'Graduate scholarship at Stanford for multidisciplinary leaders.',
      'https://knight-hennessy.stanford.edu/',
      'Stanford',
      'United States',
      37.4275,
      -122.1697,
      'Full Funding',
      'International',
      'Knight-Hennessy Scholars funds graduate study at Stanford and develops civic-minded leaders.',
      'Stanford Admission::Apply to eligible Stanford programme|Leadership::Purposeful leadership|Essays + Video::Complete KHS materials'),
  _scholarship(
      'Commonwealth Master’s Scholarship',
      'Commonwealth Scholarship Commission',
      'UK',
      'Master',
      'Oct - Dec',
      'Scholarships for students from eligible Commonwealth countries.',
      'https://cscuk.fcdo.gov.uk/scholarships/',
      'London',
      'United Kingdom',
      51.5072,
      -0.1276,
      'Full Coverage',
      'Commonwealth',
      'Commonwealth Scholarships support talented students whose study can contribute to sustainable development.',
      'Eligibility::Citizen of eligible Commonwealth country|Development Impact::Clear home-country contribution|Academic Merit::Strong undergraduate record'),
  _scholarship(
      'Eiffel Excellence Scholarship',
      'Campus France',
      'France',
      'Master',
      'Jan',
      'French government scholarship for excellent international Master and PhD applicants.',
      'https://www.campusfrance.org/en/eiffel-scholarship-program-of-excellence',
      'Paris',
      'France',
      48.8566,
      2.3522,
      'Monthly Allowance',
      'International',
      'The Eiffel programme helps French institutions attract top international students.',
      'Institution Nomination::French institution submits application|Academic Excellence::Strong record|Age Limit::Check Master or PhD limits'),
  _scholarship(
      'Orange Tulip Scholarship',
      'Nuffic Neso',
      'Netherlands',
      'Master',
      'Varies',
      'Scholarships for Indonesian students applying to selected Dutch universities.',
      'https://www.studyinnl.org/finances/orange-tulip-scholarship-programme',
      'The Hague',
      'Netherlands',
      52.0705,
      4.3007,
      'Partial / Full',
      'Indonesia',
      'Orange Tulip Scholarship supports Indonesian students applying to participating institutions in the Netherlands.',
      'Indonesia Applicant::Usually for Indonesian citizens|University Admission::Apply to participating institution|Programme Fit::Meet course-specific requirements'),
  _scholarship(
      'Türkiye Scholarships',
      'Government of Türkiye',
      'Turkey',
      'Undergraduate',
      'Feb',
      'Government-funded scholarships for international students in Turkey.',
      'https://www.turkiyeburslari.gov.tr/',
      'Ankara',
      'Turkey',
      39.9334,
      32.8597,
      'Full Coverage',
      'International',
      'Türkiye Scholarships provide university placement and funding for undergraduate and postgraduate students.',
      'Academic Criteria::Minimum academic achievement|Age Criteria::Depends on degree level|Interview::Shortlisted applicants may be interviewed'),
  _scholarship(
      'Singapore International Graduate Award',
      'A*STAR',
      'Singapore',
      'PhD',
      'Dec / Jun',
      'PhD scholarship for science and engineering research in Singapore.',
      'https://www.a-star.edu.sg/Scholarships/for-graduate-studies/singapore-international-graduate-award-singa',
      'Singapore',
      'Singapore',
      1.3521,
      103.8198,
      'Full PhD Support',
      'International',
      'SINGA supports PhD training at top Singapore research institutions and universities.',
      'Research Interest::Science or engineering focus|Academic Record::Strong Bachelor or Master record|English Skill::Good written and spoken English'),
  _scholarship(
      'ADB-Japan Scholarship Program',
      'Asian Development Bank',
      'Asia-Pacific',
      'Master',
      'Varies',
      'Scholarship for postgraduate study in economics, management, science, and technology.',
      'https://www.adb.org/work-with-us/careers/japan-scholarship-program',
      'Manila',
      'Philippines',
      14.5995,
      120.9842,
      'Full Coverage',
      'ADB Member Countries',
      'ADB-JSP supports students from developing member countries for postgraduate study in the region.',
      'Citizenship::ADB borrowing member country|Experience::Professional experience preferred|Admission::Apply to participating academic institution'),
];

Scholarship _scholarship(
  String name,
  String provider,
  String country,
  String level,
  String deadline,
  String summary,
  String url,
  String locationName,
  String locationCountry,
  double latitude,
  double longitude,
  String funding,
  String scope,
  String about,
  String requirements,
) {
  return Scholarship(
    name: name,
    provider: provider,
    country: country,
    level: level,
    status: 'open',
    deadlineLabel: deadline,
    summary: summary,
    url: url,
    heroImageAsset: name.toLowerCase().contains('chevening')
        ? 'assets/images/chevening.png'
        : 'assets/images/article.png',
    locationName: locationName,
    locationCountry: locationCountry,
    latitude: latitude,
    longitude: longitude,
    about: about,
    fundingLabel: funding,
    scopeLabel: scope,
    requirements: requirements.split('|').map((entry) {
      final parts = entry.split('::');
      return ScholarshipRequirement(
        title: parts.first,
        detail: parts.length > 1 ? parts.sublist(1).join('::') : '',
      );
    }).toList(),
    importantDates: {
      'Application Deadline': deadline,
      'Review Phase': 'Varies by programme',
      'Final Result': 'Official announcement',
    },
  );
}

const _articleSeed = [
  StudyArticle(
    id: 1,
    title: 'The Key to Success: Consistent Study Habits',
    category: 'Study Skills',
    author: 'abroad',
    dateLabel: '23 January 2026',
    summary:
        'Build a realistic study rhythm for English tests, applications, and scholarship preparation.',
    imageAsset: 'assets/images/article.png',
    content:
        'Consistent study habits are the foundation of a strong study abroad plan. Instead of waiting for long free days, create a daily 20-minute routine that you can repeat even during busy weeks.\n\nStart with one small goal: review vocabulary, answer five grammar questions, edit one paragraph of your essay, or check one scholarship requirement. Small wins protect your motivation and make large goals feel manageable.\n\nUse a simple cycle: practice, review mistakes, write one note, and repeat tomorrow. This turns preparation into evidence of progress. Over time, your IELTS score, application documents, and confidence improve together.',
  ),
  StudyArticle(
    id: 2,
    title: 'How to Build a Scholarship Shortlist',
    category: 'Scholarship',
    author: 'abroad',
    dateLabel: '4 February 2026',
    summary:
        'Learn how to compare funding, eligibility, documents, and deadlines before applying.',
    imageAsset: 'assets/images/chevening.png',
    content:
        'A strong scholarship shortlist balances ambition with realism. Choose 5 to 8 scholarships and compare them using five filters: eligibility, funding coverage, deadline, required documents, and selection focus.\n\nStart with scholarships that match your citizenship, target degree, and intended country. Then check whether the scholarship covers tuition only or also living costs, travel, insurance, and visa expenses.\n\nFinally, sort your list by deadline. Apply first to programmes with the closest closing dates and reuse your core documents carefully, but always customize your motivation letter for each scholarship.',
  ),
  StudyArticle(
    id: 3,
    title: 'IELTS Vocabulary for Study Abroad',
    category: 'English Practice',
    author: 'abroad',
    dateLabel: '12 February 2026',
    summary:
        'Focus on useful academic and application vocabulary instead of memorizing random word lists.',
    imageAsset: 'assets/images/gamification_student.png',
    content:
        'Vocabulary grows faster when words are connected to your real goals. For study abroad, prioritize words you will use in IELTS tasks, motivation letters, interviews, and scholarship forms.\n\nUseful words include eligibility, transcript, tuition, allowance, deadline, supervisor, research proposal, admission, enrollment, and accommodation. Write one sentence for each word using your own study plan.\n\nReview vocabulary with context. Instead of memorizing "deadline" alone, write: "The scholarship deadline is earlier than the university admission deadline." This helps you remember meaning, grammar, and usage together.',
  ),
  StudyArticle(
    id: 4,
    title: 'First Week Abroad Checklist',
    category: 'Arrival Guide',
    author: 'abroad',
    dateLabel: '20 February 2026',
    summary:
        'A practical arrival checklist for SIM cards, transport, housing, campus orientation, and safety.',
    imageAsset: 'assets/images/article.png',
    content:
        'Your first week abroad should focus on stability. Confirm your housing, buy a local SIM card, learn the transport route to campus, and attend orientation. These steps reduce stress before classes begin.\n\nKeep digital and printed copies of your passport, visa, acceptance letter, insurance, and emergency contacts. Save your university support office location and local emergency number.\n\nDo not try to solve everything in one day. Handle essentials first, then slowly explore the city, join student communities, and build a routine that supports both study and wellbeing.',
  ),
];
