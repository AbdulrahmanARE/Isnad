/// Small readers used by every `fromJson` in the app.
///
/// They throw a [JsonFieldException] that names the exact field, so the import
/// screen can point at the problem instead of saying "invalid file".
library;

import 'json_field_exception.dart';

String readString(Map<String, dynamic> json, String key, {String path = ''}) {
  final Object? value = json[key];
  if (value == null) {
    throw JsonFieldException(
      field: key,
      problem: JsonFieldProblem.missing,
      path: path,
    );
  }
  if (value is! String) {
    throw JsonFieldException(
      field: key,
      problem: JsonFieldProblem.wrongType,
      path: path,
    );
  }
  if (value.trim().isEmpty) {
    throw JsonFieldException(
      field: key,
      problem: JsonFieldProblem.empty,
      path: path,
    );
  }
  return value;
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
    throw JsonFieldException(
      field: key,
      problem: JsonFieldProblem.wrongType,
      path: path,
    );
  }
  return value;
}

Map<String, dynamic> readMap(
  Map<String, dynamic> json,
  String key, {
  String path = '',
}) {
  final Object? value = json[key];
  if (value == null) {
    throw JsonFieldException(
      field: key,
      problem: JsonFieldProblem.missing,
      path: path,
    );
  }
  if (value is! Map<String, dynamic>) {
    throw JsonFieldException(
      field: key,
      problem: JsonFieldProblem.wrongType,
      path: path,
    );
  }
  return value;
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
    throw JsonFieldException(
      field: key,
      problem: JsonFieldProblem.wrongType,
      path: path,
    );
  }
  return value;
}

List<dynamic> readList(
  Map<String, dynamic> json,
  String key, {
  String path = '',
}) {
  final Object? value = json[key];
  if (value == null) {
    throw JsonFieldException(
      field: key,
      problem: JsonFieldProblem.missing,
      path: path,
    );
  }
  if (value is! List<dynamic>) {
    throw JsonFieldException(
      field: key,
      problem: JsonFieldProblem.wrongType,
      path: path,
    );
  }
  return value;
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
    throw JsonFieldException(
      field: key,
      problem: JsonFieldProblem.wrongType,
      path: path,
    );
  }
  return value;
}
