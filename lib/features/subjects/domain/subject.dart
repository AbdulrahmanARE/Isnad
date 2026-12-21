import 'package:equatable/equatable.dart';

/// A subject the user keeps, so an exam is always filed under one clear name.
class Subject extends Equatable {
  const Subject({required this.id, required this.name});

  final int id;
  final String name;

  @override
  List<Object?> get props => <Object?>[id, name];
}
