import 'package:flutter/material.dart';

import '../data/db/database.dart';
import '../data/repositories/basic_session_repository.dart';
import '../data/repositories/chat_session_repository.dart';
import '../data/repositories/talk_session_repository.dart';
import '../l10n/app_localizations.dart';
import '../widgets/local_avatar.dart';
import 'basic_chat_screen.dart';
import 'chat_screen.dart';
import 'talk_chat_screen.dart';
import 'vn_player_screen.dart';
import '../data/theme/color_palette.dart';
import '../data/theme/palette_scope.dart';

/// '대화' 탭 화면. 상단이 '대화'(롤플레이)/'톡'(ZedTalk)/'기본'(범용 AI 대화)
/// 세 버튼으로 나뉘어 있고, 각각 서로 다른 세션 목록(ChatSessions/
/// TalkSessions/BasicSessions)을 로컬 DB에서 스트리밍한다.
class ConversationTab extends StatefulWidget {
  const ConversationTab({super.key});

  @override
  State<ConversationTab> createState() => _ConversationTabState();
}

class _ConversationTabState extends State<ConversationTab> {
  ColorPalette get _p => PaletteScope.of(context);
  Color get _cardBg => _p.surface;
  Color get _textPrimary => _p.textPrimary;
  Color get _mutedText => _p.textMuted;
  Color get _danger => _p.danger;
  Color get _textFaint => _p.textFaint;
  Color get _textGhost => _p.textGhost;
  late final ChatSessionRepository _sessionRepository;
  late final TalkSessionRepository _talkSessionRepository;
  late final BasicSessionRepository _basicSessionRepository;

  /// 0 = 대화(롤플레이), 1 = 톡(ZedTalk), 2 = 기본(범용 AI 대화).
  int _activeTab = 0;

  /// 톱니바퀴로 진입하는 다중 선택(체크박스) 삭제 모드. 탭을 넘어가면 항상 초기화한다.
  bool _selecting = false;
  final Set<int> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    _sessionRepository = ChatSessionRepository(AppDatabase.instance);
    _talkSessionRepository = TalkSessionRepository(AppDatabase.instance);
    _basicSessionRepository = BasicSessionRepository(AppDatabase.instance);
  }

  void _switchTab(int tab) {
    setState(() {
      _activeTab = tab;
      _selecting = false;
      _selectedIds.clear();
    });
  }

  void _toggleSelecting() {
    setState(() {
      _selecting = !_selecting;
      _selectedIds.clear();
    });
  }

  void _toggleSelected(int sessionId) {
    setState(() {
      if (!_selectedIds.add(sessionId)) _selectedIds.remove(sessionId);
    });
  }

  /// 기본 탭에서 새 범용 대화방을 만들고 바로 들어간다.
  Future<void> _createBasicSession() async {
    final newId = await _basicSessionRepository.createSession();
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BasicChatScreen(sessionId: newId)),
    );
  }

  Future<void> _confirmDeleteSelected() async {
    if (_selectedIds.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    final isTalk = _activeTab == 1;
    final isBasic = _activeTab == 2;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _cardBg,
        title: Text(
          isTalk
              ? l10n.talkDeleteConfirmTitle
              : isBasic
                  ? l10n.basicDeleteConfirmTitle
                  : l10n.conversationTabDeleteConfirmTitle,
          style: TextStyle(color: _textPrimary),
        ),
        content: Text(
          isTalk
              ? l10n.talkDeleteConfirmContent
              : isBasic
                  ? l10n.basicDeleteConfirmContent
                  : l10n.conversationTabDeleteConfirmContent,
          style: TextStyle(color: _mutedText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel, style: TextStyle(color: _mutedText)),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.commonDelete, style: TextStyle(color: _danger)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (isTalk) {
      await _talkSessionRepository.deleteMany(_selectedIds);
    } else if (isBasic) {
      await _basicSessionRepository.deleteMany(_selectedIds);
    } else {
      await _sessionRepository.deleteMany(_selectedIds);
    }
    if (!mounted) return;
    setState(() {
      _selecting = false;
      _selectedIds.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        _buildTopBar(context),
        Expanded(
          child: _activeTab == 0
              ? StreamBuilder<List<ChatSessionSummary>>(
                  stream: _sessionRepository.watchAll(),
                  builder: (context, snapshot) {
                    final sessions = snapshot.data ?? const [];
                    if (sessions.isEmpty) {
                      return Center(
                        child: Text(l10n.conversationTabEmpty, style: TextStyle(color: _textFaint, fontSize: 13)),
                      );
                    }
                    return ListView(
                      children: sessions
                          .map((s) => _ConversationTile(
                                title: s.plotTitle,
                                subtitle: s.lastMessagePreview.isEmpty
                                    ? l10n.conversationTilePlaceholder
                                    : s.lastMessagePreview,
                                imagePath: s.plotCoverImagePath,
                                pinned: s.session.pinned,
                                locked: s.session.locked,
                                selecting: _selecting,
                                selected: _selectedIds.contains(s.session.id),
                                onToggleSelected: () => _toggleSelected(s.session.id),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => s.plotType == PlotType.visualNovel
                                        ? VnPlayerScreen(sessionId: s.session.id)
                                        : ChatScreen(sessionId: s.session.id),
                                  ),
                                ),
                              ))
                          .toList(),
                    );
                  },
                )
              : _activeTab == 1
                  ? StreamBuilder<List<TalkSessionSummary>>(
                      stream: _talkSessionRepository.watchAll(),
                      builder: (context, snapshot) {
                        final sessions = snapshot.data ?? const [];
                        if (sessions.isEmpty) {
                          return Center(
                            child: Text(l10n.talkListEmpty, style: TextStyle(color: _textFaint, fontSize: 13)),
                          );
                        }
                        return ListView(
                          children: sessions
                              .map((s) => _ConversationTile(
                                    title: s.plotTitle,
                                    subtitle: s.lastMessagePreview.isEmpty
                                        ? l10n.conversationTilePlaceholder
                                        : s.lastMessagePreview,
                                    imagePath: s.plotCoverImagePath,
                                    pinned: s.session.pinned,
                                    locked: false,
                                    selecting: _selecting,
                                    selected: _selectedIds.contains(s.session.id),
                                    onToggleSelected: () => _toggleSelected(s.session.id),
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(builder: (_) => TalkChatScreen(sessionId: s.session.id)),
                                    ),
                                  ))
                              .toList(),
                        );
                      },
                    )
                  : StreamBuilder<List<BasicSessionSummary>>(
                      stream: _basicSessionRepository.watchAll(),
                      builder: (context, snapshot) {
                        final sessions = snapshot.data ?? const [];
                        if (sessions.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(l10n.basicListEmpty,
                                    style: TextStyle(color: _textFaint, fontSize: 13)),
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  onPressed: _createBasicSession,
                                  icon: Icon(Icons.add, color: _p.primary, size: 18),
                                  label: Text(l10n.basicNewChatButton,
                                      style: TextStyle(color: _p.primary)),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: _p.primary),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20)),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        return ListView(
                          children: sessions
                              .map((s) => _ConversationTile(
                                    title: s.session.title,
                                    subtitle: s.lastMessagePreview.isEmpty
                                        ? l10n.conversationTilePlaceholder
                                        : s.lastMessagePreview,
                                    imagePath: null,
                                    pinned: false,
                                    locked: false,
                                    selecting: _selecting,
                                    selected: _selectedIds.contains(s.session.id),
                                    onToggleSelected: () => _toggleSelected(s.session.id),
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              BasicChatScreen(sessionId: s.session.id)),
                                    ),
                                  ))
                              .toList(),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_selecting) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: [
            Text(
              l10n.conversationTabSelectedCount(_selectedIds.length),
              style: TextStyle(color: _textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            IconButton(
              onPressed: _selectedIds.isEmpty ? null : _confirmDeleteSelected,
              icon: Icon(
                Icons.delete_outline,
                color: _selectedIds.isEmpty ? _textGhost : _danger,
                size: 22,
              ),
            ),
            IconButton(
              onPressed: _toggleSelecting,
              icon: Icon(Icons.close, color: _textPrimary, size: 22),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _switchTab(0),
            child: Text(
              l10n.conversationTabTitle,
              style: TextStyle(
                color: _activeTab == 0 ? _textPrimary : _textFaint,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          GestureDetector(
            onTap: () => _switchTab(1),
            child: Text(
              l10n.conversationTabTalkLabel,
              style: TextStyle(
                color: _activeTab == 1 ? _textPrimary : _textFaint,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 16),
          GestureDetector(
            onTap: () => _switchTab(2),
            child: Text(
              l10n.conversationTabBasicLabel,
              style: TextStyle(
                color: _activeTab == 2 ? _textPrimary : _textFaint,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Spacer(),
          if (_activeTab == 2)
            GestureDetector(
              onTap: _createBasicSession,
              child: Icon(Icons.add_circle_outline, color: _textPrimary, size: 24),
            )
          else
            Icon(Icons.manage_search, color: _textPrimary, size: 24),
          const SizedBox(width: 16),
          GestureDetector(
            onTap: _toggleSelecting,
            child: Icon(Icons.settings_outlined, color: _textPrimary, size: 22),
          ),
        ],
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.pinned,
    required this.locked,
    required this.selecting,
    required this.selected,
    required this.onToggleSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String? imagePath;
  final bool pinned;
  final bool locked;
  final bool selecting;
  final bool selected;
  final VoidCallback onToggleSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: selecting ? onToggleSelected : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (selecting) ...[
              Checkbox(
                value: selected,
                onChanged: (_) => onToggleSelected(),
                activeColor: PaletteScope.of(context).primary,
              ),
              const SizedBox(width: 4),
            ],
            LocalAvatar(imagePath: imagePath, radius: 22, icon: Icons.person),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(
                            color: PaletteScope.of(context).textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      if (pinned) Icon(Icons.push_pin, color: PaletteScope.of(context).textFaint, size: 13),
                      if (locked) Icon(Icons.lock_outline, color: PaletteScope.of(context).textFaint, size: 13),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(color: PaletteScope.of(context).textFaint, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
