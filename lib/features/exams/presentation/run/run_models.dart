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
  });

  final RunQuestionFilter filter;
  final bool shuffleQuestions;
  final bool shuffleOptions;

  /// How many questions to solve. Resolved against the filtered list.
  final int count;
}

/// One question as it is presented in a run: the options may be reordered.
class RunQuestion {
  const RunQuestion({required this.question, required this.options});

  final Question question;
  final List<QuestionOption> options;
}
