import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/subject_repository.dart';
import '../domain/subject.dart';

/// The subject list, for both the settings screen and the import picker.
class SubjectsCubit extends Cubit<List<Subject>> {
  SubjectsCubit(this._repository) : super(const <Subject>[]);

  final SubjectRepository _repository;

  Future<void> load() async {
    final List<Subject> subjects = await _repository.list();
    if (isClosed) {
      return;
    }
    emit(subjects);
  }

  Future<void> add(String name) async {
    if (name.trim().isEmpty) {
      return;
    }
    await _repository.add(name);
    await load();
  }

  Future<void> rename(Subject subject, String name) async {
    if (name.trim().isEmpty) {
      return;
    }
    await _repository.rename(subject.id, name);
    await load();
  }

  Future<void> delete(Subject subject) async {
    await _repository.delete(subject.id);
    await load();
  }

  Future<int> examCount(Subject subject) => _repository.examCount(subject);
}
