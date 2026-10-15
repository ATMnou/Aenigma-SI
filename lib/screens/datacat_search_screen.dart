import 'package:flutter/material.dart';

import '../data/explore/datacat_client.dart';
import '../data/theme/color_palette.dart';
import '../data/theme/palette_scope.dart';
import '../l10n/app_localizations.dart';
import 'import_flow.dart';

/// Datacat 공개 캐릭터 검색 화면. 결과를 고르면 V2 카드를 내려받아 가져온다.
class DatacatSearchScreen extends StatefulWidget {
  const DatacatSearchScreen({super.key});

  @override
  State<DatacatSearchScreen> createState() => _DatacatSearchScreenState();
}

class _DatacatSearchScreenState extends State<DatacatSearchScreen> {
  ColorPalette get _p => PaletteScope.of(context);
  late final DatacatClient _client;
  final _searchController = TextEditingController();

  String _query = '';
  List<DatacatCharacterSummary> _results = [];
  bool _hasMore = false;
  bool _searching = false;
  bool _loadingMore = false;
  bool _importing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _client = DatacatClient();
    _search();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (_searching) return;
    setState(() {
      _searching = true;
      _error = null;
      _query = _searchController.text.trim();
    });
    try {
      final page = await _client.search(_query);
      if (!mounted) return;
      setState(() {
        _results = page.nodes;
        _hasMore = page.hasMore;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _results = [];
        _error = e.toString();
      });
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _results.isEmpty) return;
    setState(() => _loadingMore = true);
    try {
      final page = await _client.search(_query, offset: _results.length);
      if (!mounted) return;
      final known = _results.map((r) => r.characterId).toSet();
      final added = page.nodes.where((n) => !known.contains(n.characterId)).toList();
      setState(() {
        _results = [..._results, ...added];
        _hasMore = page.hasMore;
      });
    } catch (_) {
      // 더 보기 실패는 조용히 무시한다.
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _import(DatacatCharacterSummary summary) async {
    if (_importing) return;
    setState(() => _importing = true);
    try {
      final card = await _client.fetchCard(summary);
      if (!mounted) return;
      await runCardImportFlow(context, card);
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
          l10n.exploreDatacatSectionTitle,
          style: TextStyle(color: _p.textPrimary, fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchController,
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
                  Icon(Icons.cloud_off, color: _p.danger, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.createTabImportFailureMessage(_error ?? 'error'),
                      style: TextStyle(color: _p.textSecondary, fontSize: 12.5),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _searching && _results.isEmpty
                ? Center(child: CircularProgressIndicator(color: _p.primary))
                : _results.isEmpty
                    ? Center(
                        child: Text(
                          l10n.exploreChubSearchEmpty,
                          style: TextStyle(color: _p.textFaint, fontSize: 13),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _results.length + (_hasMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index >= _results.length) {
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
                          final node = _results[index];
                          return _DatacatResultTile(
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

class _DatacatResultTile extends StatelessWidget {
  const _DatacatResultTile({required this.node, required this.importing, required this.onTap});

  final DatacatCharacterSummary node;
  final bool importing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = PaletteScope.of(context);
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
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              node.name,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (node.isNsfw)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: p.danger.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '19',
                                style: TextStyle(color: p.danger, fontSize: 10),
                              ),
                            ),
                        ],
                      ),
                      if (node.creator.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          'by ${node.creator}',
                          style: TextStyle(color: p.textFaint, fontSize: 11.5),
                        ),
                      ],
                      if (node.tagline.trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          node.tagline,
                          style: TextStyle(color: p.textSecondary, fontSize: 12),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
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
