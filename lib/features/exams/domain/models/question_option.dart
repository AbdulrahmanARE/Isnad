import 'package:equatable/equatable.dart';

import '../../../../core/json/json_reader.dart';

class QuestionOption extends Equatable {
  const QuestionOption({required this.id, required this.text});

  factory QuestionOption.fromJson(Map<String, dynamic> json, {String path = ''}) {
    return QuestionOption(
      id: readString(json, 'id', path: path),
      text: readString(json, 'text', path: path),
    );
  }

  final String id;
  final String text;

  @override
  List<Object?> get props => [id, text];
}
