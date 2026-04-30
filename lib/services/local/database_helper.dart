import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../models/university.dart';

enum BookmarkInsertStatus { inserted, duplicate }

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'study_abroad_companion.db';
  static const _dbVersion = 3;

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

    await db.insert(
      'quiz_progress',
      {'id': 1},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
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
}
