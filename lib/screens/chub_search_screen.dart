import 'package:flutter/material.dart';

import '../data/explore/chub_client.dart';
import '../data/theme/color_palette.dart';
import '../data/theme/palette_scope.dart';
import '../l10n/app_localizations.dart';
import 'import_flow.dart';

/// Chub AI 캐릭터 검색 화면. 결과를 고르면 정의까지 내려받아 카드로 가져온다.
class ChubSearchScreen extends StatefulWidget {
  const ChubSearchScreen({super.key});

  @override
  State<ChubSearchScreen> createState() => _ChubSearchScreenState();
}

class _ChubSearchScreenState extends State<ChubSearchScreen> {
  ColorPalette get _p => PaletteScope.of(context);
  late final ChubClient _client;
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();

  String _query = '';
  ChubSearchPage? _page;
  bool _searching = false;
  bool _loadingMore = false;
  bool _importing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _client = ChubClient();
    _searchController.text = 'assistant';
    _search();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _searchController.text.trim();
    if (query.isEmpty || _searching) return;
    setState(() {
      _searching = true;
      _error = null;
      _query = query;
    });
    try {
      final page = await _client.search(query);
      if (!mounted) return;
      setState(() => _page = page);
    } on ChubBlockedException {
      if (!mounted) return;
      setState(() {
        _page = null;
        _error = 'blocked';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _page = null;
        _error = e.toString();
      });
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _loadMore() async {
    final cursor = _page?.nextCursor;
    if (cursor == null || _loadingMore) return;
    setState(() => _loadingMore = true);
    try {
      final next = await _client.search(_query, cursor: cursor);
      if (!mounted) return;
      final merged = _page!.nodes.toList()..addAll(next.nodes);
      setState(() => _page = ChubSearchPage(
            nodes: merged,
            totalCount: next.totalCount,
            nextCursor: next.nextCursor,
          ));
    } catch (_) {
      // 더 보기 실패는 조용히 무시한다(이미 첫 페이지는 보이니까).
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _import(ChubCharacterSummary summary) async {
    if (_importing) {
      return;
    }
    setState(() => _importing = true);
    try {
      final card = await _client.fetchCard(summary);
      if (!mounted) return;
      await runCardImportFlow(context, card);
    } on ChubBlockedException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.exploreChubCountryBlocked)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.createTabImportFailureMessage(e)),
        ),
      );
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: _p.textPrimary, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n.exploreChubSectionTitle,
          style: TextStyle(color: _p.textPrimary, fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchController,
              focusNode: _focusNode,
              onSubmitted: (_) => _search(),
              style: TextStyle(color: _p.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                hintText: l10n.exploreChubSearchHint,
                hintStyle: TextStyle(color: _p.textFaint, fontSize: 13),
                prefixIcon: Icon(Icons.search, color: _p.textSecondary, size: 20),
                filled: true,
                fillColor: _p.surfaceAlt,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.block, color: _p.danger, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _error == 'blocked'
                          ? l10n.exploreChubCountryBlocked
                          : l10n.createTabImportFailureMessage(_error ?? 'error'),
                      style: TextStyle(color: _p.textSecondary, fontSize: 12.5),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _searching && _page == null
                ? Center(child: CircularProgressIndicator(color: _p.primary))
                : (_page == null || _page!.nodes.isEmpty)
                    ? Center(
                        child: Text(
                          l10n.exploreChubSearchEmpty,
                          style: TextStyle(color: _p.textFaint, fontSize: 13),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount:
                            _page!.nodes.length + (_page!.nextCursor != null ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index >= _page!.nodes.length) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Center(
                                child: _loadingMore
                                    ? SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2, color: _p.primary),
                                      )
                                    : TextButton(
                                        onPressed: _loadMore,
                                        child: Text(
                                          l10n.exploreChubLoadMore,
                                          style: TextStyle(color: _p.primary, fontSize: 13.5),
                                        ),
                                      ),
                              ),
                            );
                          }
                          final node = _page!.nodes[index];
                          return _ChubResultTile(
                            node: node,
                            importing: _importing,
                            onTap: () => _import(node),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _ChubResultTile extends StatelessWidget {
  const _ChubResultTile({required this.node, required this.importing, required this.onTap});

  final ChubCharacterSummary node;
  final bool importing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = PaletteScope.of(context);
    final tags = node.tags.take(3).map((t) => '#$t').join(' ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: p.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: importing ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: node.avatarUrl.isNotEmpty
                      ? Image.network(
                          node.avatarUrl,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 56,
                            height: 56,
                            color: p.border,
                            child: Icon(Icons.pets, color: p.textSecondary, size: 20),
                          ),
                        )
                      : Container(
                          width: 56,
                          height: 56,
                          color: p.border,
                          child: Icon(Icons.pets, color: p.textSecondary, size: 20),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        node.name,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        node.creator.isEmpty ? '' : 'by ${node.creator}',
                        style: TextStyle(color: p.textFaint, fontSize: 11.5),
                      ),
                      if (node.tagline.trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          node.tagline,
                          style: TextStyle(color: p.textSecondary, fontSize: 12),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.star, color: p.primary, size: 12),
                          const SizedBox(width: 3),
                          Text(
                            '${node.starCount}',
                            style: TextStyle(color: p.textSecondary, fontSize: 11.5),
                          ),
                          if (tags.isNotEmpty) ...[
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                tags,
                                style: TextStyle(color: p.textFaint, fontSize: 11),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  importing ? Icons.hourglass_top : Icons.download,
                  color: p.primary,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
