import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../models/university.dart';

enum BookmarkInsertStatus { inserted, duplicate }

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'study_abroad_companion.db';
  static const _dbVersion = 2;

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
      },
      onOpen: (db) async {
        await _createTables(db);
      },
    );
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS bookmark_university (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        country TEXT NOT NULL,
        web_page TEXT,
        UNIQUE(name, country)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS cached_universities (
        name TEXT NOT NULL,
        country TEXT NOT NULL,
        website TEXT
      )
    ''');
  }

  Future<BookmarkInsertStatus> insertBookmarkedUniversity(University university) async {
    final db = await database;
    final result = await db.insert(
      'bookmark_university',
      {
        'name': university.name,
        'country': university.country,
        'web_page': university.webPages.isNotEmpty ? university.webPages.first : null,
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
        'website': university.webPages.isNotEmpty ? university.webPages.first : null,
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
              if ((row['website'] as String?) != null && (row['website'] as String).isNotEmpty)
                row['website'] as String,
            ],
          ),
        )
        .toList();
  }
}
