import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Owns the SQLite file and its schema.
///
/// Version 1 holds imported exams, their questions, options and sources.
/// Version 2 adds exam runs: saved attempts with their answers and score.
/// Version 3 adds the subjects list the user keeps, so a subject has one name.
/// Version 4 records how long an attempt actually ran.
/// Version 5 records whether a correct answer moves the run on by itself, and
/// version 6 how long it waits before it does.
class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  static const int schemaVersion = 6;
  static const String fileName = 'isnad.db';

  static Future<AppDatabase> open({String? path}) async {
    final String databasePath =
        path ?? p.join(await getDatabasesPath(), fileName);
    final Database database = await openDatabase(
      databasePath,
      version: schemaVersion,
      onConfigure: (Database db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (Database db, int version) => createSchema(db),
      onUpgrade: (Database db, int oldVersion, int newVersion) async {
        if (oldVersion < 2) {
          await _createExamRuns(db);
        }
        if (oldVersion < 3) {
          await _createSubjects(db);
        }
        if (oldVersion < 4) {
          await _addElapsedSeconds(db);
        }
        if (oldVersion < 5) {
          await _addAutoAdvance(db);
        }
        if (oldVersion < 6) {
          await _addAutoAdvanceDelay(db);
        }
      },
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
    await _createExamRuns(db);
    await _createSubjects(db);
  }

  /// The subjects the user keeps. Exam rows still carry the name, so the
  /// dashboard and the filters need no join, but the name comes from here.
  static Future<void> _createSubjects(Database db) async {
    await db.execute('''
      CREATE TABLE subjects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');
    // Whatever the user already has becomes the starting list.
    await db.execute('''
      INSERT OR IGNORE INTO subjects (name)
      SELECT DISTINCT subject_name FROM exams WHERE subject_name <> ''
    ''');
  }

  /// A run is one attempt: which questions in which order, what was answered,
  /// where the user stopped, and the score once they finish.
  static Future<void> _createExamRuns(Database db) async {
    await db.execute('''
      CREATE TABLE exam_runs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        exam_id INTEGER NOT NULL,
        filter TEXT NOT NULL,
        shuffle_questions INTEGER NOT NULL,
        shuffle_options INTEGER NOT NULL,
        question_count INTEGER NOT NULL,
        auto_advance INTEGER NOT NULL DEFAULT 1,
        auto_advance_ms INTEGER NOT NULL DEFAULT 900,
        question_ids TEXT NOT NULL,
        answers TEXT NOT NULL,
        current_index INTEGER NOT NULL,
        total INTEGER NOT NULL,
        started_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        elapsed_seconds INTEGER NOT NULL DEFAULT 0,
        finished_at TEXT,
        score_percent INTEGER,
        correct_count INTEGER,
        FOREIGN KEY (exam_id) REFERENCES exams (id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_exam_runs_exam ON exam_runs (exam_id, finished_at)',
    );
  }

  /// Version 4: the seconds the attempt ran, so a run picked up tomorrow does
  /// not count the night it sat closed.
  static Future<void> _addElapsedSeconds(Database db) async {
    await db.execute(
      'ALTER TABLE exam_runs ADD COLUMN elapsed_seconds INTEGER NOT NULL '
      'DEFAULT 0',
    );
  }

  /// Version 5: whether answering correctly moves the run on by itself. Runs
  /// saved before this keep the behaviour they were created with.
  static Future<void> _addAutoAdvance(Database db) async {
    await db.execute(
      'ALTER TABLE exam_runs ADD COLUMN auto_advance INTEGER NOT NULL '
      'DEFAULT 1',
    );
  }

  /// Version 6: how long the correct answer stays on screen before the run
  /// moves on, so the pace is the user's to choose.
  static Future<void> _addAutoAdvanceDelay(Database db) async {
    await db.execute(
      'ALTER TABLE exam_runs ADD COLUMN auto_advance_ms INTEGER NOT NULL '
      'DEFAULT 900',
    );
  }

  Future<void> close() => db.close();
}
