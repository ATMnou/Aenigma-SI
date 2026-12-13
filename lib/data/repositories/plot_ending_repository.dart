import 'package:drift/drift.dart';

import '../db/database.dart';

/// 엔딩 플러그인의 '엔딩 모음'.
class PlotEndingRepository {
  PlotEndingRepository(this._db);

  final AppDatabase _db;

  Stream<List<PlotEnding>> watchByPlot(int plotId) {
    return (_db.select(_db.plotEndings)
          ..where((e) => e.plotId.equals(plotId))
          ..orderBy([(e) => OrderingTerm.desc(e.createdAt)]))
        .watch();
  }

  Future<PlotEnding?> getById(int id) =>
      (_db.select(_db.plotEndings)..where((e) => e.id.equals(id))).getSingleOrNull();

  Future<int> add({
    required int plotId,
    required int? sessionId,
    required String title,
    required String summary,
    required String epilogue,
    required String tone,
  }) {
    return _db.into(_db.plotEndings).insert(
          PlotEndingsCompanion.insert(
            plotId: plotId,
            sessionId: Value(sessionId),
            title: title,
            summary: Value(summary),
            epilogue: Value(epilogue),
            tone: Value(tone),
          ),
        );
  }

  Future<void> delete(int id) => (_db.delete(_db.plotEndings)..where((e) => e.id.equals(id))).go();
}
