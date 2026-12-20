import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Owns the SQLite file and its schema.
///
/// Version 1 holds imported exams, their questions, options and sources.
/// Attempts arrive with the exam-run phase and get their own version bump.
class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  static const int schemaVersion = 1;
  static const String fileName = 'isnad.db';

  static Future<AppDatabase> open({String? path}) async {
    final String databasePath =
        path ?? p.join(await getDatabasesPath(), fileName);
    final Database database = await openDatabase(
      databasePath,
      version: schemaVersion,
      onConfigure: (Database db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (Database db, int version) => createSchema(db),
    );
    return AppDatabase._(database);
  }

  static Future<void> createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE exams (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        subject_name TEXT NOT NULL,
        subject_code TEXT,
        language TEXT NOT NULL,
        imported_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE sources (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        exam_id INTEGER NOT NULL,
        source_id TEXT NOT NULL,
        file_name TEXT NOT NULL,
        type TEXT,
        FOREIGN KEY (exam_id) REFERENCES exams (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE questions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        exam_id INTEGER NOT NULL,
        external_id TEXT NOT NULL,
        position INTEGER NOT NULL,
        type TEXT NOT NULL,
        text TEXT NOT NULL,
        correct_option_ids TEXT NOT NULL,
        hint TEXT,
        explanation TEXT,
        difficulty TEXT,
        topic TEXT,
        chapter TEXT,
        evidence_status TEXT,
        evidence_notes TEXT,
        FOREIGN KEY (exam_id) REFERENCES exams (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE question_options (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        question_id INTEGER NOT NULL,
        option_id TEXT NOT NULL,
        text TEXT NOT NULL,
        position INTEGER NOT NULL,
        FOREIGN KEY (question_id) REFERENCES questions (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE question_sources (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        question_id INTEGER NOT NULL,
        source_id TEXT NOT NULL,
        file_name TEXT,
        page INTEGER,
        chapter TEXT,
        quote TEXT NOT NULL,
        FOREIGN KEY (question_id) REFERENCES questions (id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_questions_exam ON questions (exam_id, position)',
    );
    await db.execute(
      'CREATE INDEX idx_options_question ON question_options (question_id, position)',
    );
    await db.execute('CREATE INDEX idx_sources_exam ON sources (exam_id)');
    await db.execute(
      'CREATE INDEX idx_question_sources_question '
      'ON question_sources (question_id)',
    );
  }

  Future<void> close() => db.close();
}
