/// Why a field in an imported file could not be used.
enum JsonFieldProblem { missing, wrongType, empty }

/// Thrown by every `fromJson` in the app when a field is unusable.
///
/// It carries the field and the problem instead of a sentence, so the screen
/// can show the message in the user's language.
class JsonFieldException implements Exception {
  const JsonFieldException({
    required this.field,
    required this.problem,
    this.path = '',
  });

  final String field;
  final JsonFieldProblem problem;
  final String path;

  String get fullPath => path.isEmpty ? field : '$path.$field';

  @override
  String toString() => 'JsonFieldException($fullPath, $problem)';
}
