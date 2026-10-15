import 'dart:io';

import 'package:flutter/material.dart';

import '../data/theme/palette_scope.dart';
import '../l10n/app_localizations.dart';
import 'chub_search_screen.dart';
import 'datacat_search_screen.dart';
import 'web_clone_screen.dart';

/// 탐색 탭. Chub AI 카드 검색과 JanitorAI·Zeta 웹뷰 복제로 가는 입구다.
class ExploreTab extends StatelessWidget {
  const ExploreTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = PaletteScope.of(context);
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          l10n.exploreTitle,
          style: TextStyle(color: p.textPrimary, fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionCard(
            icon: Icons.travel_explore,
            title: l10n.exploreChubSectionTitle,
            subtitle: l10n.exploreChubSectionSubtitle,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ChubSearchScreen()),
            ),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            icon: Icons.pets,
            title: l10n.exploreDatacatSectionTitle,
            subtitle: l10n.exploreDatacatSectionSubtitle,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const DatacatSearchScreen()),
            ),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            icon: Icons.web,
            title: l10n.exploreWebCloneSectionTitle,
            subtitle: l10n.exploreWebCloneSectionSubtitle,
            onTap: () => _openWebClone(context),
          ),
          if (!(Platform.isAndroid || Platform.isWindows)) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.info_outline, color: p.textFaint, size: 14),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.exploreWebCloneUnsupportedPlatform,
                    style: TextStyle(color: p.textFaint, fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _openWebClone(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = PaletteScope.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              ListTile(
                leading: Icon(Icons.person_search, color: p.textPrimary),
                title: Text('JanitorAI', style: TextStyle(color: p.textPrimary)),
                subtitle: Text(
                  l10n.exploreCloneJanitorSubtitle,
                  style: TextStyle(color: p.textFaint, fontSize: 12),
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const WebCloneScreen(provider: WebCloneProvider.janitorAi),
                    ),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.auto_stories, color: p.textPrimary),
                title: Text(l10n.exploreCloneZetaTitle, style: TextStyle(color: p.textPrimary)),
                subtitle: Text(
                  l10n.exploreCloneZetaSubtitle,
                  style: TextStyle(color: p.textFaint, fontSize: 12),
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const WebCloneScreen(provider: WebCloneProvider.zeta),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = PaletteScope.of(context);
    return Material(
      color: p.surfaceAlt,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: p.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: p.primary, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(color: p.textSecondary, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: p.textSecondary, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}