import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../domain/subject.dart';

/// Keeps the user's subject list. Renaming or deleting a subject also updates
/// the exams filed under it, so nothing is left pointing at a stale name.
class SubjectRepository {
  SubjectRepository(this._database);

  final AppDatabase _database;

  Future<List<Subject>> list() async {
    final List<Map<String, Object?>> rows = await _database.db.query(
      'subjects',
      orderBy: 'name',
    );
    return rows
        .map(
          (Map<String, Object?> row) => Subject(
            id: row['id']! as int,
            name: row['name']! as String,
          ),
        )
        .toList(growable: false);
  }

  /// Adds a subject, or returns the existing one with the same name.
  Future<Subject> add(String name) async {
    final String clean = name.trim();
    final Database db = _database.db;
    await db.insert(
      'subjects',
      <String, Object?>{'name': clean},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    final List<Map<String, Object?>> rows = await db.query(
      'subjects',
      where: 'name = ?',
      whereArgs: <Object?>[clean],
      limit: 1,
    );
    return Subject(id: rows.first['id']! as int, name: clean);
  }

  Future<void> rename(int id, String name) async {
    final String clean = name.trim();
    final List<Map<String, Object?>> rows = await _database.db.query(
      'subjects',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) {
      return;
    }
    final String oldName = rows.first['name']! as String;

    await _database.db.transaction<void>((Transaction txn) async {
      await txn.update(
        'subjects',
        <String, Object?>{'name': clean},
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
      await txn.update(
        'exams',
        <String, Object?>{'subject_name': clean},
        where: 'subject_name = ?',
        whereArgs: <Object?>[oldName],
      );
    });
  }

  /// How many exams are filed under this subject.
  Future<int> examCount(Subject subject) async {
    final List<Map<String, Object?>> rows = await _database.db.rawQuery(
      'SELECT COUNT(*) AS count FROM exams WHERE subject_name = ?',
      <Object?>[subject.name],
    );
    return (rows.first['count'] as int?) ?? 0;
  }

  Future<void> delete(int id) async {
    await _database.db.delete(
      'subjects',
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }
}
