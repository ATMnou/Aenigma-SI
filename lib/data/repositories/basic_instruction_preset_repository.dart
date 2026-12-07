import 'package:drift/drift.dart';

import '../db/database.dart';

/// 기본 대화 Instructions 프리셋 CRUD. 이름 붙여 저장해뒀다가 불러쓴다.
class BasicInstructionPresetRepository {
  BasicInstructionPresetRepository(this._db);

  final AppDatabase _db;

  Stream<List<BasicInstructionPreset>> watchAll() {
    return (_db.select(_db.basicInstructionPresets)
          ..orderBy([(p) => OrderingTerm.desc(p.id)]))
        .watch();
  }

  Future<List<BasicInstructionPreset>> getAll() {
    return (_db.select(_db.basicInstructionPresets)
          ..orderBy([(p) => OrderingTerm.desc(p.id)]))
        .get();
  }

  Future<int> save({required String name, required String content}) {
    return _db.into(_db.basicInstructionPresets).insert(
          BasicInstructionPresetsCompanion.insert(
            name: name,
            content: Value(content),
          ),
        );
  }

  Future<void> delete(int id) =>
      (_db.delete(_db.basicInstructionPresets)..where((p) => p.id.equals(id))).go();
}
