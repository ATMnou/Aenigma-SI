import 'package:drift/drift.dart';

import '../db/database.dart';

/// 세션마다 1행씩 쌓이는 장기 기억(오래된 대화 요약) CRUD.
class ChatMemoryRepository {
  ChatMemoryRepository(this._db);

  final AppDatabase _db;

  Future<ChatMemorySummary?> getForSession(int sessionId) {
    return (_db.select(_db.chatMemorySummaries)..where((s) => s.sessionId.equals(sessionId))).getSingleOrNull();
  }

  Stream<ChatMemorySummary?> watchForSession(int sessionId) {
    return (_db.select(_db.chatMemorySummaries)..where((s) => s.sessionId.equals(sessionId)))
        .watchSingleOrNull();
  }

  /// 사용자가 기억을 직접 고쳤을 때. 지금까지 요약된 범위는 [text]로 고정하고, 이후에
  /// 잘려나가는 대화만 자동 요약이 뒤에 이어 붙인다. 비우면 저장된 기억을 지운다(대화가
  /// 컨텍스트를 넘으면 다시 자동으로 만들어진다).
  Future<void> savePinned(int sessionId, String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      await (_db.delete(_db.chatMemorySummaries)..where((s) => s.sessionId.equals(sessionId))).go();
      return;
    }
    final coveredUpTo = (await getForSession(sessionId))?.coveredUpToMessageId ?? 0;
    await upsert(sessionId: sessionId, coveredUpToMessageId: coveredUpTo, summaryText: trimmed);
    await (_db.update(_db.chatMemorySummaries)..where((s) => s.sessionId.equals(sessionId))).write(
      ChatMemorySummariesCompanion(pinnedText: Value(trimmed), pinnedUpToMessageId: Value(coveredUpTo)),
    );
  }

  Future<void> clearPinned(int sessionId) {
    return (_db.update(_db.chatMemorySummaries)..where((s) => s.sessionId.equals(sessionId))).write(
      const ChatMemorySummariesCompanion(pinnedText: Value(null), pinnedUpToMessageId: Value(null)),
    );
  }

  /// 세션당 요약은 하나뿐이라(누적/재요약 방식), 있으면 덮어쓰고 없으면 새로 만든다.
  Future<void> upsert({
    required int sessionId,
    required int coveredUpToMessageId,
    required String summaryText,
  }) async {
    final existing = await getForSession(sessionId);
    if (existing == null) {
      await _db.into(_db.chatMemorySummaries).insert(
            ChatMemorySummariesCompanion.insert(
              sessionId: sessionId,
              coveredUpToMessageId: coveredUpToMessageId,
              summaryText: summaryText,
            ),
          );
    } else {
      await (_db.update(_db.chatMemorySummaries)..where((s) => s.id.equals(existing.id))).write(
        ChatMemorySummariesCompanion(
          coveredUpToMessageId: Value(coveredUpToMessageId),
          summaryText: Value(summaryText),
          updatedAt: Value(DateTime.now()),
        ),
      );
    }
  }
}
