import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../domain/models/exam.dart';
import '../domain/models/exam_summary.dart';
import '../domain/models/question.dart';
import '../domain/models/question_option.dart';
import '../domain/models/source_evidence.dart';

/// Reads and writes imported exams in the local database.
///
/// An exam is saved in one transaction: either the whole exam lands or nothing
/// does, so a failed import can never leave half a test behind.
class ExamRepository {
  ExamRepository(this._database);

  final AppDatabase _database;

  Future<int> saveExam(Exam exam) {
    final Database db = _database.db;
    return db.transaction<int>((Transaction txn) async {
      final int examId = await txn.insert('exams', <String, Object?>{
        'title': exam.title,
        'description': exam.description,
        'subject_name': exam.subject.name,
        'subject_code': exam.subject.code,
        'language': exam.language.jsonValue,
        'imported_at': DateTime.now().toUtc().toIso8601String(),
      });

      for (final ExamSource source in exam.sources) {
        await txn.insert('sources', <String, Object?>{
          'exam_id': examId,
          'source_id': source.id,
          'file_name': source.fileName,
          'type': source.type,
        });
      }

      for (var index = 0; index < exam.questions.length; index++) {
        final Question question = exam.questions[index];
        final int questionId = await txn.insert('questions', <String, Object?>{
          'exam_id': examId,
          'external_id': question.id,
          'position': index,
          'type': question.type.jsonValue,
          'text': question.text,
          'correct_option_ids': jsonEncode(question.correctOptionIds),
          'hint': question.hint,
          'explanation': question.explanation,
          'difficulty': question.difficulty,
          'topic': question.topic,
          'chapter': question.chapter,
          'evidence_status': question.sourceEvidence?.status.jsonValue,
          'evidence_notes': question.sourceEvidence?.notes,
        });

        for (var optionIndex = 0;
            optionIndex < question.options.length;
            optionIndex++) {
          final QuestionOption option = question.options[optionIndex];
          await txn.insert('question_options', <String, Object?>{
            'question_id': questionId,
            'option_id': option.id,
            'text': option.text,
            'position': optionIndex,
          });
        }

        final SourceEvidence? evidence = question.sourceEvidence;
        if (evidence == null) {
          continue;
        }
        for (final SourceReference reference in evidence.references) {
          await txn.insert('question_sources', <String, Object?>{
            'question_id': questionId,
            'source_id': reference.sourceId,
            'file_name': reference.fileName,
            'page': reference.page,
            'chapter': reference.chapter,
            'quote': reference.quote,
          });
        }
      }

      return examId;
    });
  }

  Future<Exam?> loadExam(int examId) async {
    final Database db = _database.db;
    final List<Map<String, Object?>> examRows = await db.query(
      'exams',
      where: 'id = ?',
      whereArgs: <Object?>[examId],
      limit: 1,
    );
    if (examRows.isEmpty) {
      return null;
    }
    final Map<String, Object?> examRow = examRows.first;

    final List<Map<String, Object?>> sourceRows = await db.query(
      'sources',
      where: 'exam_id = ?',
      whereArgs: <Object?>[examId],
    );

    final List<Map<String, Object?>> questionRows = await db.query(
      'questions',
      where: 'exam_id = ?',
      whereArgs: <Object?>[examId],
      orderBy: 'position',
    );

    final List<Question> questions = <Question>[];
    for (final Map<String, Object?> row in questionRows) {
      final int questionId = row['id']! as int;
      final List<Map<String, Object?>> optionRows = await db.query(
        'question_options',
        where: 'question_id = ?',
        whereArgs: <Object?>[questionId],
        orderBy: 'position',
      );
      final List<Map<String, Object?>> referenceRows = await db.query(
        'question_sources',
        where: 'question_id = ?',
        whereArgs: <Object?>[questionId],
      );

      questions.add(
        Question(
          id: row['external_id']! as String,
          type: QuestionType.fromJson(row['type']! as String),
          text: row['text']! as String,
          options: List<QuestionOption>.unmodifiable(
            optionRows.map(
              (Map<String, Object?> option) => QuestionOption(
                id: option['option_id']! as String,
                text: option['text']! as String,
              ),
            ),
          ),
          correctOptionIds: List<String>.unmodifiable(
            (jsonDecode(row['correct_option_ids']! as String) as List<dynamic>)
                .map((dynamic id) => id as String),
          ),
          hint: row['hint'] as String?,
          explanation: row['explanation'] as String?,
          difficulty: row['difficulty'] as String?,
          topic: row['topic'] as String?,
          chapter: row['chapter'] as String?,
          sourceEvidence: _evidence(row, referenceRows),
        ),
      );
    }

    return Exam(
      title: examRow['title']! as String,
      description: examRow['description'] as String?,
      subject: ExamSubject(
        name: examRow['subject_name']! as String,
        code: examRow['subject_code'] as String?,
      ),
      language: ExamLanguage.fromJson(examRow['language']! as String),
      sources: List<ExamSource>.unmodifiable(
        sourceRows.map(
          (Map<String, Object?> source) => ExamSource(
            id: source['source_id']! as String,
            fileName: source['file_name']! as String,
            type: source['type'] as String?,
          ),
        ),
      ),
      questions: List<Question>.unmodifiable(questions),
    );
  }

  Future<List<ExamSummary>> listExams() async {
    final List<Map<String, Object?>> rows = await _database.db.rawQuery('''
      SELECT e.id,
             e.title,
             e.subject_name,
             e.imported_at,
             COUNT(q.id) AS question_count,
             (SELECT r.score_percent
                FROM exam_runs r
               WHERE r.exam_id = e.id AND r.finished_at IS NOT NULL
               ORDER BY r.finished_at DESC, r.id DESC
               LIMIT 1) AS last_score,
             EXISTS(SELECT 1
                      FROM exam_runs r
                     WHERE r.exam_id = e.id AND r.finished_at IS NULL
                   ) AS has_open_run
      FROM exams e
      LEFT JOIN questions q ON q.exam_id = e.id
      GROUP BY e.id
      ORDER BY e.imported_at DESC, e.id DESC
    ''');

    return rows.map((Map<String, Object?> row) {
      return ExamSummary(
        id: row['id']! as int,
        title: row['title']! as String,
        subjectName: row['subject_name']! as String,
        questionCount: (row['question_count'] as int?) ?? 0,
        importedAt: DateTime.parse(row['imported_at']! as String).toLocal(),
        lastScorePercent: row['last_score'] as int?,
        hasOpenRun: ((row['has_open_run'] as int?) ?? 0) == 1,
      );
    }).toList(growable: false);
  }

  /// Every subject name the user already has an exam in, for the picker.
  Future<List<String>> listSubjectNames() async {
    final List<Map<String, Object?>> rows = await _database.db.rawQuery(
      'SELECT DISTINCT subject_name FROM exams ORDER BY subject_name',
    );
    return rows
        .map((Map<String, Object?> row) => row['subject_name']! as String)
        .toList(growable: false);
  }

  /// Renames an exam without touching its questions or its attempts.
  Future<void> renameExam(int examId, String title) async {
    await _database.db.update(
      'exams',
      <String, Object?>{'title': title},
      where: 'id = ?',
      whereArgs: <Object?>[examId],
    );
  }

  /// Deletes the exam with its questions, sources and attempts.
  Future<void> deleteExam(int examId) async {
    await _database.db.delete(
      'exams',
      where: 'id = ?',
      whereArgs: <Object?>[examId],
    );
  }

  SourceEvidence? _evidence(
    Map<String, Object?> row,
    List<Map<String, Object?>> referenceRows,
  ) {
    final String? status = row['evidence_status'] as String?;
    if (status == null) {
      return null;
    }
    return SourceEvidence(
      status: EvidenceStatus.fromJson(status),
      notes: row['evidence_notes'] as String?,
      references: List<SourceReference>.unmodifiable(
        referenceRows.map(
          (Map<String, Object?> reference) => SourceReference(
            sourceId: reference['source_id']! as String,
            quote: reference['quote']! as String,
            fileName: reference['file_name'] as String?,
            page: reference['page'] as int?,
            chapter: reference['chapter'] as String?,
          ),
        ),
      ),
    );
  }
}
