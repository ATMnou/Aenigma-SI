import 'package:drift/drift.dart';

import '../db/database.dart';

/// 기본(범용 AI 대화) 세션 1건 + 목록 표시용 부가 정보(마지막 메시지 미리보기).
class BasicSessionSummary {
  const BasicSessionSummary({
    required this.session,
    required this.lastMessagePreview,
  });

  final BasicSession session;
  final String lastMessagePreview;
}

/// 대화 탭 '기본' 목록과 세션 생성/삭제를 담당한다.
class BasicSessionRepository {
  BasicSessionRepository(this._db);

  final AppDatabase _db;

  Stream<List<BasicSessionSummary>> watchAll() {
    final query = _db.select(_db.basicSessions)
      ..orderBy([
        (s) => OrderingTerm.desc(s.updatedAt),
        (s) => OrderingTerm.desc(s.id),
      ]);
    return query.watch().asyncMap((sessions) async {
      final summaries = <BasicSessionSummary>[];
      for (final session in sessions) {
        summaries.add(BasicSessionSummary(
          session: session,
          lastMessagePreview: await _lastMessagePreview(session.id),
        ));
      }
      return summaries;
    });
  }

  Future<String> _lastMessagePreview(int sessionId) async {
    final message = await (_db.select(_db.basicMessages)
          ..where((m) => m.sessionId.equals(sessionId))
          ..orderBy([(m) => OrderingTerm.desc(m.id)])
          ..limit(1))
        .getSingleOrNull();
    if (message == null) return '';
    if (message.content.trim().isNotEmpty) return message.content;
    if (message.attachmentPath != null) return '[첨부]';
    return '';
  }

  Future<BasicSession?> getById(int id) =>
      (_db.select(_db.basicSessions)..where((s) => s.id.equals(id))).getSingleOrNull();

  Future<int> createSession({int? presetId, String? title}) async {
    final resolvedPresetId = presetId ?? await _defaultAiPresetId();
    return _db.into(_db.basicSessions).insert(
          BasicSessionsCompanion.insert(
            title: Value(title ?? '새 대화'),
            presetId: Value(resolvedPresetId),
          ),
        );
  }

  Future<int?> _defaultAiPresetId() async {
    final preset = await (_db.select(_db.aiPresets)..where((p) => p.isDefault.equals(true))..limit(1))
        .getSingleOrNull();
    return preset?.id;
  }

  Future<void> setPreset(int sessionId, int presetId) {
    return (_db.update(_db.basicSessions)..where((s) => s.id.equals(sessionId))).write(
      BasicSessionsCompanion(presetId: Value(presetId), updatedAt: Value(DateTime.now())),
    );
  }

  Future<void> setInstructions(int sessionId, String instructions) {
    return (_db.update(_db.basicSessions)..where((s) => s.id.equals(sessionId))).write(
      BasicSessionsCompanion(instructions: Value(instructions), updatedAt: Value(DateTime.now())),
    );
  }

  Future<void> setTitle(int sessionId, String title) {
    return (_db.update(_db.basicSessions)..where((s) => s.id.equals(sessionId))).write(
      BasicSessionsCompanion(title: Value(title), updatedAt: Value(DateTime.now())),
    );
  }

  Future<void> touch(int sessionId) {
    return (_db.update(_db.basicSessions)..where((s) => s.id.equals(sessionId))).write(
      BasicSessionsCompanion(updatedAt: Value(DateTime.now())),
    );
  }

  Future<void> delete(int sessionId) =>
      (_db.delete(_db.basicSessions)..where((s) => s.id.equals(sessionId))).go();

  Future<void> deleteMany(Iterable<int> sessionIds) =>
      (_db.delete(_db.basicSessions)..where((s) => s.id.isIn(sessionIds))).go();
}
