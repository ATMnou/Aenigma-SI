import 'package:drift/drift.dart';

import '../db/database.dart';

/// 기본(범용 AI 대화) 메시지 CRUD. 턴/버전 없이 보낸 순서 그대로 쌓는다.
class BasicMessageRepository {
  BasicMessageRepository(this._db);

  final AppDatabase _db;

  Stream<List<BasicMessage>> watchBySession(int sessionId) {
    return (_db.select(_db.basicMessages)
          ..where((m) => m.sessionId.equals(sessionId))
          ..orderBy([(m) => OrderingTerm.asc(m.id)]))
        .watch();
  }

  Future<List<BasicMessage>> getBySession(int sessionId) {
    return (_db.select(_db.basicMessages)
          ..where((m) => m.sessionId.equals(sessionId))
          ..orderBy([(m) => OrderingTerm.asc(m.id)]))
        .get();
  }

  Future<int> send({
    required int sessionId,
    required BasicMessageSender sender,
    required String content,
    String? attachmentPath,
    TalkAttachmentType? attachmentType,
    String? attachmentText,
  }) async {
    final id = await _db.into(_db.basicMessages).insert(
          BasicMessagesCompanion.insert(
            sessionId: sessionId,
            sender: sender,
            content: Value(content),
            attachmentPath: Value(attachmentPath),
            attachmentType: Value(attachmentType),
            attachmentText: Value(attachmentText),
          ),
        );
    await (_db.update(_db.basicSessions)..where((s) => s.id.equals(sessionId))).write(
      BasicSessionsCompanion(updatedAt: Value(DateTime.now())),
    );
    return id;
  }

  Future<void> delete(int messageId) =>
      (_db.delete(_db.basicMessages)..where((m) => m.id.equals(messageId))).go();

  /// 유저 말풍선 메뉴의 '여기서 삭제'. 그 메시지부터(포함) 이후 전부 지운다.
  Future<void> deleteFrom(int sessionId, int messageId) => (_db.delete(_db.basicMessages)
        ..where((m) => m.sessionId.equals(sessionId) & m.id.isBiggerOrEqualValue(messageId)))
      .go();

  Future<void> updateContent(int messageId, String content) {
    return (_db.update(_db.basicMessages)..where((m) => m.id.equals(messageId))).write(
      BasicMessagesCompanion(content: Value(content)),
    );
  }
}
