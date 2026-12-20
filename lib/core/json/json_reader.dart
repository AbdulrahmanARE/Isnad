/// Small readers used by every `fromJson` in the app.
///
/// They throw a [FormatException] that names the exact field, so the import
/// screen can point at the problem instead of saying "invalid file".
library;

String readString(Map<String, dynamic> json, String key, {String path = ''}) {
  final Object? value = json[key];
  if (value is String && value.trim().isNotEmpty) {
    return value;
  }
  throw FormatException('${_prefix(path)}$key must be a non-empty string');
}

String? readOptionalString(
  Map<String, dynamic> json,
  String key, {
  String path = '',
}) {
  final Object? value = json[key];
  if (value == null) {
    return null;
  }
  if (value is! String) {
    throw FormatException('${_prefix(path)}$key must be a string or null');
  }
  return value;
}

Map<String, dynamic> readMap(
  Map<String, dynamic> json,
  String key, {
  String path = '',
}) {
  final Object? value = json[key];
  if (value is Map<String, dynamic>) {
    return value;
  }
  throw FormatException('${_prefix(path)}$key must be an object');
}

Map<String, dynamic>? readOptionalMap(
  Map<String, dynamic> json,
  String key, {
  String path = '',
}) {
  final Object? value = json[key];
  if (value == null) {
    return null;
  }
  if (value is! Map<String, dynamic>) {
    throw FormatException('${_prefix(path)}$key must be an object or null');
  }
  return value;
}

List<dynamic> readList(
  Map<String, dynamic> json,
  String key, {
  String path = '',
}) {
  final Object? value = json[key];
  if (value is List<dynamic>) {
    return value;
  }
  throw FormatException('${_prefix(path)}$key must be a list');
}

int? readOptionalInt(
  Map<String, dynamic> json,
  String key, {
  String path = '',
}) {
  final Object? value = json[key];
  if (value == null) {
    return null;
  }
  if (value is! int) {
    throw FormatException('${_prefix(path)}$key must be a whole number or null');
  }
  return value;
}

String _prefix(String path) => path.isEmpty ? '' : '$path.';
