import 'package:equatable/equatable.dart';

import '../../../../core/json/json_field_exception.dart';
import '../../../../core/json/json_reader.dart';

enum EvidenceStatus {
  supported('supported'),
  inferred('inferred'),
  notFound('not_found');

  const EvidenceStatus(this.jsonValue);

  final String jsonValue;

  static EvidenceStatus fromJson(String value) {
    return switch (value) {
      'supported' => EvidenceStatus.supported,
      'inferred' => EvidenceStatus.inferred,
      'not_found' => EvidenceStatus.notFound,
      _ => throw JsonFieldException(
          field: 'status',
          problem: JsonFieldProblem.wrongType,
        ),
    };
  }
}

class SourceReference extends Equatable {
  const SourceReference({
    required this.sourceId,
    required this.quote,
    this.fileName,
    this.page,
    this.chapter,
  });

  factory SourceReference.fromJson(
    Map<String, dynamic> json, {
    String path = '',
  }) {
    return SourceReference(
      sourceId: readString(json, 'sourceId', path: path),
      quote: readString(json, 'quote', path: path),
      fileName: readOptionalString(json, 'fileName', path: path),
      page: readOptionalInt(json, 'page', path: path),
      chapter: readOptionalString(json, 'chapter', path: path),
    );
  }

  final String sourceId;
  final String quote;
  final String? fileName;
  final int? page;
  final String? chapter;

  @override
  List<Object?> get props => [sourceId, quote, fileName, page, chapter];
}

class SourceEvidence extends Equatable {
  const SourceEvidence({
    required this.status,
    required this.references,
    this.notes,
  });

  factory SourceEvidence.fromJson(
    Map<String, dynamic> json, {
    String path = '',
  }) {
    final List<dynamic> rawReferences = readList(json, 'references', path: path);
    return SourceEvidence(
      status: EvidenceStatus.fromJson(readString(json, 'status', path: path)),
      references: _parseReferences(rawReferences, path),
      notes: readOptionalString(json, 'notes', path: path),
    );
  }

  final EvidenceStatus status;
  final List<SourceReference> references;
  final String? notes;

  @override
  List<Object?> get props => [status, references, notes];
}

List<SourceReference> _parseReferences(List<dynamic> raw, String path) {
  final List<SourceReference> parsed = <SourceReference>[];
  for (var index = 0; index < raw.length; index++) {
    parsed.add(
      SourceReference.fromJson(
        raw[index] as Map<String, dynamic>,
        path: '${path.isEmpty ? '' : '$path.'}references[$index]',
      ),
    );
  }
  return List<SourceReference>.unmodifiable(parsed);
}
