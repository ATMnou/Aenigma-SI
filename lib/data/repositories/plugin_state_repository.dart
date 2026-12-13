import 'package:drift/drift.dart';

import '../db/database.dart';
import '../plugins/plot_plugin_settings.dart';
import '../plugins/plugin_state.dart';
import 'chat_turn_repository.dart';

/// 플러그인 상태 스냅샷의 키. 한 턴의 한 버전마다 상태가 하나씩 있다.
typedef PluginStateKey = ({int turnId, int versionIndex});

/// 타임라인(턴 순서와 각 턴의 활성 버전) + 저장된 스냅샷으로 '지금' 상태를 계산한다.
/// 저장소와 채팅 화면이 같은 규칙을 쓰도록 순수 함수로 분리했다.
class PluginTimelineResolver {
  /// [turns]는 화면 순서대로 정렬된, 상태를 계산할 범위의 턴들이다. 마지막으로 스냅샷이 있는
  /// 턴의 상태를 돌려주고, 하나도 없으면 [initial]을 돌려준다. [sourceKey]는 그 스냅샷의 키
  /// (없으면 null)이다.
  static ({PluginState state, PluginStateKey? sourceKey}) resolve({
    required List<PluginStateKey> turns,
    required Map<PluginStateKey, PluginState> records,
    required PluginState initial,
  }) {
    for (final key in turns.reversed) {
      final record = records[key];
      if (record != null) return (state: record, sourceKey: key);
    }
    return (state: initial, sourceKey: null);
  }

  /// 타임라인 말풍선들에서 턴 순서(중복 제거)와 활성 버전을 뽑는다.
  static List<PluginStateKey> turnsOf(List<ChatTimelineItem> items) {
    final seen = <int>{};
    final result = <PluginStateKey>[];
    for (final item in items) {
      final turn = item.turn;
      if (turn == null || !seen.add(turn.id)) continue;
      result.add((turnId: turn.id, versionIndex: turn.activeVersionIndex));
    }
    return result;
  }
}

/// [ChatPluginStates] 테이블과 플롯/인트로에 저장된 플러그인 설정을 다룬다.
class PluginStateRepository {
  PluginStateRepository(this._db);

  final AppDatabase _db;

  Future<PlotPluginSettings> settingsFor(int plotId) async {
    final plot = await (_db.select(_db.plots)..where((p) => p.id.equals(plotId))).getSingleOrNull();
    return PlotPluginSettings.fromJsonString(plot?.pluginSettings);
  }

  /// 인트로 버전 순서대로 각 버전의 초기 설정.
  Future<List<IntroPluginSetup>> introSetupsFor(int plotId) async {
    final versions = await (_db.select(_db.introVersions)
          ..where((v) => v.plotId.equals(plotId))
          ..orderBy([(v) => OrderingTerm.asc(v.sortOrder)]))
        .get();
    return versions.map((v) => IntroPluginSetup.fromJsonString(v.pluginInitialState)).toList();
  }

  static PluginState initialFrom(List<IntroPluginSetup> setups, int introIndex) {
    if (setups.isEmpty) return const IntroPluginSetup().toInitialState();
    return setups[introIndex.clamp(0, setups.length - 1)].toInitialState();
  }

  Future<void> setIntroSetup(int introVersionId, IntroPluginSetup setup) {
    return (_db.update(_db.introVersions)..where((v) => v.id.equals(introVersionId))).write(
      IntroVersionsCompanion(pluginInitialState: Value(setup.toJsonString())),
    );
  }

  Stream<List<IntroVersion>> watchIntroVersions(int plotId) {
    return (_db.select(_db.introVersions)
          ..where((v) => v.plotId.equals(plotId))
          ..orderBy([(v) => OrderingTerm.asc(v.sortOrder)]))
        .watch();
  }

  /// 세션의 첫 턴(대화 시작 시 심어지는 인트로 턴) id. 인트로 줄이 하나도 없어 화면에는
  /// 안 보이더라도 턴 자체는 만들어진다.
  Future<ChatTurn?> introTurnOf(int sessionId) {
    return (_db.select(_db.chatTurns)
          ..where((t) => t.sessionId.equals(sessionId))
          ..orderBy([(t) => OrderingTerm.asc(t.id)])
          ..limit(1))
        .getSingleOrNull();
  }

  Stream<Map<PluginStateKey, PluginState>> watchSession(int sessionId) {
    return (_db.select(_db.chatPluginStates)..where((s) => s.sessionId.equals(sessionId))).watch().map(_toMap);
  }

  Future<Map<PluginStateKey, PluginState>> _recordsOnce(int sessionId) async {
    return _toMap(await (_db.select(_db.chatPluginStates)..where((s) => s.sessionId.equals(sessionId))).get());
  }

  static Map<PluginStateKey, PluginState> _toMap(List<ChatPluginState> rows) => {
        for (final row in rows)
          (turnId: row.turnId, versionIndex: row.versionIndex): PluginState.fromJsonString(row.stateJson),
      };

  Future<PluginState?> getRecord(int turnId, int versionIndex) async {
    final row = await (_db.select(_db.chatPluginStates)
          ..where((s) => s.turnId.equals(turnId) & s.versionIndex.equals(versionIndex))
          ..limit(1))
        .getSingleOrNull();
    return row == null ? null : PluginState.fromJsonString(row.stateJson);
  }

  Future<void> saveRecord({
    required int sessionId,
    required int turnId,
    required int versionIndex,
    required PluginState state,
  }) async {
    await _db.transaction(() async {
      await (_db.delete(_db.chatPluginStates)
            ..where((s) => s.turnId.equals(turnId) & s.versionIndex.equals(versionIndex)))
          .go();
      await _db.into(_db.chatPluginStates).insert(
            ChatPluginStatesCompanion.insert(
              sessionId: sessionId,
              turnId: turnId,
              versionIndex: Value(versionIndex),
              stateJson: state.toJsonString(),
            ),
          );
    });
  }

  /// [beforeTurnId] 턴 직전까지의 상태(null이면 지금 상태)와 그 출처.
  Future<({PluginState state, PluginStateKey? sourceKey, List<PluginStateKey> turns})> stateBefore({
    required int sessionId,
    required int plotId,
    int? beforeTurnId,
  }) async {
    final timeline = await ChatTurnRepository(_db).timelineOnce(sessionId);
    var turns = PluginTimelineResolver.turnsOf(timeline);
    if (beforeTurnId != null) {
      final index = turns.indexWhere((t) => t.turnId == beforeTurnId);
      if (index != -1) turns = turns.sublist(0, index);
    }
    final introTurn = await introTurnOf(sessionId);
    final initial = initialFrom(await introSetupsFor(plotId), introTurn?.activeVersionIndex ?? 0);
    final resolved = PluginTimelineResolver.resolve(
      turns: turns,
      records: await _recordsOnce(sessionId),
      initial: initial,
    );
    return (state: resolved.state, sourceKey: resolved.sourceKey, turns: turns);
  }

  /// 플레이어가 지금 상태를 직접 바꿀 때(예: 퀘스트 지우기). 타임라인의 마지막 턴에 결과를
  /// 남긴다 - 그 턴에 스냅샷이 없으면 직전 상태를 이어받은 새 스냅샷을 만든다.
  Future<void> updateCurrent({
    required int sessionId,
    required int plotId,
    required PluginState Function(PluginState current) mutate,
  }) async {
    final current = await stateBefore(sessionId: sessionId, plotId: plotId);
    PluginStateKey? target = current.turns.isEmpty ? null : current.turns.last;
    if (target == null) {
      final intro = await introTurnOf(sessionId);
      if (intro == null) return;
      target = (turnId: intro.id, versionIndex: intro.activeVersionIndex);
    }
    final base = current.sourceKey == target ? current.state : current.state.carriedForward();
    await saveRecord(
      sessionId: sessionId,
      turnId: target.turnId,
      versionIndex: target.versionIndex,
      state: mutate(base),
    );
  }

  /// 특정 턴 스냅샷의 턴 전용 값(주사위 결과, 엔딩 제안 넘기기)을 바꾼다.
  Future<void> updateRecord({
    required int sessionId,
    required int turnId,
    required int versionIndex,
    required PluginState Function(PluginState record) mutate,
  }) async {
    final record = await getRecord(turnId, versionIndex);
    if (record == null) return;
    await saveRecord(sessionId: sessionId, turnId: turnId, versionIndex: versionIndex, state: mutate(record));
  }

  /// '여기서부터 새로하기'로 복제한 세션에 플러그인 상태도 함께 옮긴다. 복제된 턴은 원래 턴의
  /// 활성 버전만 버전 0으로 옮겨지므로 그에 맞춰 키를 바꾼다. 인트로 턴은 스냅샷이 없더라도
  /// 원래 고른 인트로 버전의 초기 상태를 고정해 둬야 새 세션에서 엉뚱한 인트로 초기값으로
  /// 바뀌지 않는다.
  Future<void> copyForFork({
    required int plotId,
    required int oldSessionId,
    required int newSessionId,
    required Map<int, int> turnIdMap,
  }) async {
    if (turnIdMap.isEmpty) return;
    final oldTurns = await (_db.select(_db.chatTurns)..where((t) => t.id.isIn(turnIdMap.keys))).get();
    final records = await _recordsOnce(oldSessionId);
    final introTurn = await introTurnOf(oldSessionId);
    for (final turn in oldTurns) {
      var record = records[(turnId: turn.id, versionIndex: turn.activeVersionIndex)];
      if (record == null && turn.id == introTurn?.id) {
        record = initialFrom(await introSetupsFor(plotId), turn.activeVersionIndex);
      }
      if (record == null) continue;
      await saveRecord(sessionId: newSessionId, turnId: turnIdMap[turn.id]!, versionIndex: 0, state: record);
    }
  }
}
