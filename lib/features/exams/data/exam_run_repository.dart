import 'dart:convert';

import '../../../core/database/app_database.dart';
import '../domain/models/exam_run.dart';
import '../presentation/run/run_models.dart';

/// Reads and writes attempts, so a run survives closing the app and every
/// finished attempt keeps its own score.
class ExamRunRepository {
  ExamRunRepository(this._database, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _database;

  /// The clock the elapsed time is measured with; tests pass their own.
  final DateTime Function() _clock;

  /// Creates the row for a fresh attempt and returns its id.
  Future<int> startRun(ExamRun run, {DateTime? startedAt}) async {
    final DateTime now = (startedAt ?? _clock()).toUtc();
    return _database.db.insert('exam_runs', <String, Object?>{
      'exam_id': run.examId,
      'filter': run.config.filter.name,
      'shuffle_questions': run.config.shuffleQuestions ? 1 : 0,
      'shuffle_options': run.config.shuffleOptions ? 1 : 0,
      'question_count': run.config.count,
      'question_ids': jsonEncode(run.questionIds),
      'answers': _encodeAnswers(run.answers),
      'current_index': run.currentIndex,
      'total': run.total,
      'started_at': now.toIso8601String(),
      'updated_at': now.toIso8601String(),
    });
  }

  /// Saves the answers so far. Called on every answer, so it stays cheap.
  Future<void> saveProgress({
    required int runId,
    required Map<int, Set<String>> answers,
    required int currentIndex,
  }) async {
    final DateTime now = _clock().toUtc();
    await _database.db.update(
      'exam_runs',
      <String, Object?>{
        'answers': _encodeAnswers(answers),
        'current_index': currentIndex,
        'updated_at': now.toIso8601String(),
        'elapsed_seconds': await _elapsedAfter(runId, now),
      },
      where: 'id = ?',
      whereArgs: <Object?>[runId],
    );
  }

  /// Adds the seconds since the last save to the attempt's running total, so
  /// the time it sat closed between sessions is never counted.
  Future<int> _elapsedAfter(int runId, DateTime now) async {
    final List<Map<String, Object?>> rows = await _database.db.query(
      'exam_runs',
      columns: <String>['elapsed_seconds', 'updated_at'],
      where: 'id = ?',
      whereArgs: <Object?>[runId],
      limit: 1,
    );
    if (rows.isEmpty) {
      return 0;
    }
    final int soFar = (rows.first['elapsed_seconds'] as int?) ?? 0;
    final DateTime last = DateTime.parse(rows.first['updated_at']! as String);
    final int delta = now.difference(last).inSeconds;
    return soFar + (delta > 0 ? delta : 0);
  }

  /// Closes the attempt with its score. A finished run is never resumed.
  Future<void> finishRun({
    required int runId,
    required int scorePercent,
    required int correctCount,
  }) async {
    final DateTime now = _clock().toUtc();
    await _database.db.update(
      'exam_runs',
      <String, Object?>{
        'finished_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
        'elapsed_seconds': await _elapsedAfter(runId, now),
        'score_percent': scorePercent,
        'correct_count': correctCount,
      },
      where: 'id = ?',
      whereArgs: <Object?>[runId],
    );
  }

  /// Picks an open attempt back up. The clock restarts now, so the hours the
  /// app was closed never land in the attempt's time.
  Future<ExamRun?> resumeRun(int runId) async {
    await _database.db.update(
      'exam_runs',
      <String, Object?>{
        'updated_at': _clock().toUtc().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: <Object?>[runId],
    );
    return runById(runId);
  }

  /// The attempt the user has not finished yet, newest first.
  Future<ExamRun?> openRun(int examId) async {
    final List<Map<String, Object?>> rows = await _database.db.query(
      'exam_runs',
      where: 'exam_id = ? AND finished_at IS NULL',
      whereArgs: <Object?>[examId],
      orderBy: 'updated_at DESC, id DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : _fromRow(rows.first);
  }

  /// The newest attempt the user left open, whatever exam it belongs to.
  Future<ExamRun?> latestOpenRun() async {
    final List<Map<String, Object?>> rows = await _database.db.query(
      'exam_runs',
      where: 'finished_at IS NULL',
      orderBy: 'updated_at DESC, id DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : _fromRow(rows.first);
  }

  Future<ExamRun?> runById(int runId) async {
    final List<Map<String, Object?>> rows = await _database.db.query(
      'exam_runs',
      where: 'id = ?',
      whereArgs: <Object?>[runId],
      limit: 1,
    );
    return rows.isEmpty ? null : _fromRow(rows.first);
  }

  /// Every finished attempt for one exam, newest first.
  Future<List<ExamRun>> finishedRuns(int examId) async {
    final List<Map<String, Object?>> rows = await _database.db.query(
      'exam_runs',
      where: 'exam_id = ? AND finished_at IS NOT NULL',
      whereArgs: <Object?>[examId],
      orderBy: 'finished_at DESC, id DESC',
    );
    return rows.map(_fromRow).toList(growable: false);
  }

  /// Drops every attempt of an exam, used when the exam itself goes away.
  Future<void> deleteForExam(int examId) async {
    await _database.db.delete(
      'exam_runs',
      where: 'exam_id = ?',
      whereArgs: <Object?>[examId],
    );
  }

  String _encodeAnswers(Map<int, Set<String>> answers) {
    return jsonEncode(
      answers.map(
        (int index, Set<String> picked) =>
            MapEntry<String, List<String>>('$index', picked.toList()),
      ),
    );
  }

  Map<int, Set<String>> _decodeAnswers(String raw) {
    final Map<String, dynamic> decoded =
        jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (String key, dynamic value) => MapEntry<int, Set<String>>(
        int.parse(key),
        (value as List<dynamic>).map((dynamic id) => '$id').toSet(),
      ),
    );
  }

  ExamRun _fromRow(Map<String, Object?> row) {
    final List<dynamic> ids =
        jsonDecode(row['question_ids']! as String) as List<dynamic>;
    final DateTime? finishedAt = row['finished_at'] == null
        ? null
        : DateTime.parse(row['finished_at']! as String).toLocal();

    return ExamRun(
      id: row['id']! as int,
      examId: row['exam_id']! as int,
      config: RunConfig(
        filter: RunQuestionFilter.values.firstWhere(
          (RunQuestionFilter filter) =>
              filter.name == (row['filter']! as String),
          orElse: () => RunQuestionFilter.all,
        ),
        shuffleQuestions: (row['shuffle_questions']! as int) == 1,
        shuffleOptions: (row['shuffle_options']! as int) == 1,
        count: row['question_count']! as int,
      ),
      questionIds: ids.map((dynamic id) => '$id').toList(growable: false),
      answers: _decodeAnswers(row['answers']! as String),
      currentIndex: row['current_index']! as int,
      total: row['total']! as int,
      finishedAt: finishedAt,
      scorePercent: row['score_percent'] as int?,
      correctCount: row['correct_count'] as int?,
      elapsedSeconds: (row['elapsed_seconds'] as int?) ?? 0,
    );
  }
}
