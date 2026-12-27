import '../../domain/models/question.dart';
import '../../domain/models/question_option.dart';

/// Which questions the user wants in this run.
enum RunQuestionFilter { all, mcqOnly, tfOnly }

/// The choices made on the exam settings screen before a run starts.
class RunConfig {
  const RunConfig({
    required this.filter,
    required this.shuffleQuestions,
    required this.shuffleOptions,
    required this.count,
    this.autoAdvanceOnCorrect = true,
    this.autoAdvanceDelayMs = defaultAutoAdvanceDelayMs,
  });

  final RunQuestionFilter filter;
  final bool shuffleQuestions;
  final bool shuffleOptions;

  /// How many questions to solve. Resolved against the filtered list.
  final int count;

  /// Whether a correct answer moves the run on by itself after a short pause.
  /// A wrong or unanswered question always waits for the user.
  final bool autoAdvanceOnCorrect;

  /// How long that pause lasts, in milliseconds.
  final int autoAdvanceDelayMs;

  /// The pause a run starts with when the user has not picked one.
  static const int defaultAutoAdvanceDelayMs = 900;

  /// The paces the settings screen offers, in milliseconds: quick to slow.
  static const List<int> autoAdvanceDelayChoices = <int>[500, 900, 1400, 2000];
}

/// One question as it is presented in a run: the options may be reordered.
class RunQuestion {
  const RunQuestion({required this.question, required this.options});

  final Question question;
  final List<QuestionOption> options;
}

/// How long an attempt took, as minutes and seconds, with hours only when the
/// attempt really ran that long.
String formatElapsed(int seconds) {
  final int safe = seconds < 0 ? 0 : seconds;
  final int hours = safe ~/ 3600;
  final int minutes = (safe % 3600) ~/ 60;
  final int rest = safe % 60;
  String two(int value) => value.toString().padLeft(2, '0');
  return hours > 0
      ? '$hours:${two(minutes)}:${two(rest)}'
      : '${two(minutes)}:${two(rest)}';
}

/// The attempt's time so far: what its earlier sessions took, plus this one.
/// The screen works it out from a clock it owns, so nothing has to race over a
/// saved value.
int elapsedSoFar({
  required int carriedSeconds,
  required DateTime sessionStart,
  required DateTime now,
}) {
  final int delta = now.difference(sessionStart).inSeconds;
  return carriedSeconds + (delta > 0 ? delta : 0);
}
