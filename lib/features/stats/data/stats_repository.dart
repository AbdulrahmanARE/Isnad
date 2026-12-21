import '../../exams/data/exam_repository.dart';
import '../../exams/data/exam_run_repository.dart';
import '../../exams/domain/models/exam_run.dart';
import '../../exams/domain/models/exam_summary.dart';
import '../domain/stats_summary.dart';

/// Turns saved attempts into the numbers the dashboard shows. The rows are
/// small, so the maths happens here in Dart rather than in SQL.
class StatsRepository {
  StatsRepository(this._exams, this._runs);

  final ExamRepository _exams;
  final ExamRunRepository _runs;

  Future<StatsSummary> load() async {
    final List<ExamSummary> exams = await _exams.listExams();
    final Map<int, String> subjectByExam = <int, String>{
      for (final ExamSummary exam in exams) exam.id: exam.subjectName,
    };

    final List<ExamRun> runs = <ExamRun>[];
    for (final ExamSummary exam in exams) {
      runs.addAll(await _runs.finishedRuns(exam.id));
    }

    if (runs.isEmpty) {
      return const StatsSummary.empty();
    }

    var answered = 0;
    var correct = 0;
    var scoreSum = 0;
    var best = 0;

    final Map<String, List<ExamRun>> bySubject = <String, List<ExamRun>>{};
    for (final ExamRun run in runs) {
      answered += run.answers.length;
      correct += run.correctCount ?? 0;
      scoreSum += run.scorePercent ?? 0;
      best = (run.scorePercent ?? 0) > best ? run.scorePercent! : best;
      final String subject = subjectByExam[run.examId] ?? '';
      bySubject.putIfAbsent(subject, () => <ExamRun>[]).add(run);
    }

    final List<SubjectStats> subjects = bySubject.entries.map((
      MapEntry<String, List<ExamRun>> entry,
    ) {
      final List<ExamRun> subjectRuns = entry.value;
      final int subjectCorrect = subjectRuns.fold<int>(
        0,
        (int sum, ExamRun run) => sum + (run.correctCount ?? 0),
      );
      final int subjectAnswered = subjectRuns.fold<int>(
        0,
        (int sum, ExamRun run) => sum + run.answers.length,
      );
      final int subjectBest = subjectRuns.fold<int>(
        0,
        (int best, ExamRun run) =>
            (run.scorePercent ?? 0) > best ? run.scorePercent! : best,
      );
      final int subjectSum = subjectRuns.fold<int>(
        0,
        (int sum, ExamRun run) => sum + (run.scorePercent ?? 0),
      );

      return SubjectStats(
        name: entry.key,
        attempts: subjectRuns.length,
        bestScore: subjectBest,
        averageScore: (subjectSum / subjectRuns.length).round(),
        correct: subjectCorrect,
        answered: subjectAnswered,
      );
    }).toList()
      ..sort((SubjectStats a, SubjectStats b) =>
          b.attempts.compareTo(a.attempts));

    return StatsSummary(
      attempts: runs.length,
      answered: answered,
      correct: correct,
      averageScore: (scoreSum / runs.length).round(),
      bestScore: best,
      subjects: subjects,
    );
  }
}
