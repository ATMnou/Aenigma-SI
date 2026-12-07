import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/theme/color_palette.dart';
import '../data/theme/palette_scope.dart';
import '../l10n/app_localizations.dart';

class _ApiKeyProviderLink {
  const _ApiKeyProviderLink({
    required this.name,
    required this.description,
    required this.url,
    this.referralNote,
  });

  final String name;
  final String description;
  final String url;
  final String? referralNote;
}

/// AI 프리셋 설정 화면 > 'API 키 발급 안내' 버튼이 여는 다이얼로그. 추천/일반/국내
/// 세 탭으로 나눠 각 키 발급 페이지로 바로 이동할 수 있다. 레퍼럴 안내는 추천
/// 탭(NanoGPT)에만 표시하고, 일반·국내 탭에는 표시하지 않는다.
Future<void> showApiKeyGuideDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  final recommended = [
    _ApiKeyProviderLink(
      name: 'OpenRouter',
      description: l10n.apiKeyGuideOpenRouterDescription,
      url: 'https://openrouter.ai/keys',
    ),
    _ApiKeyProviderLink(
      name: 'NanoGPT',
      description: l10n.apiKeyGuideNanoGptDescription,
      url: 'https://nano-gpt.com/r/UqWTLb7y',
      referralNote: l10n.apiKeyGuideNanoGptReferralNote,
    ),
  ];
  final general = [
    _ApiKeyProviderLink(
      name: 'Featherless',
      description: l10n.apiKeyGuideFeatherlessDescription,
      url: 'https://featherless.ai/',
    ),
    _ApiKeyProviderLink(
      name: 'AtlasCloud',
      description: l10n.apiKeyGuideAtlasCloudDescription,
      url: 'https://www.atlascloud.ai',
    ),
    _ApiKeyProviderLink(
      name: 'OrcaRouter',
      description: l10n.apiKeyGuideOrcaRouterDescription,
      url: 'https://orcarouter.ai',
    ),
    _ApiKeyProviderLink(
      name: 'Refuseless',
      description: l10n.apiKeyGuideRefuselessDescription,
      url: 'https://refuseless.com',
    ),
  ];
  final korea = [
    _ApiKeyProviderLink(
      name: 'KT Token Factory',
      description: l10n.apiKeyGuideKtTokenFactoryDescription,
      url: 'https://tokenfactory.kt.com',
    ),
    _ApiKeyProviderLink(
      name: 'BizRouter',
      description: l10n.apiKeyGuideBizRouterDescription,
      url: 'https://bizrouter.ai',
    ),
    _ApiKeyProviderLink(
      name: 'Cafe24 LLM Router',
      description: l10n.apiKeyGuideCafe24Description,
      url: 'https://llm-router.cafe24.com',
    ),
  ];

  return showDialog(
    context: context,
    builder: (dialogContext) {
      final p = PaletteScope.of(dialogContext);
      return DefaultTabController(
        length: 3,
        child: AlertDialog(
          backgroundColor: p.surface,
          title: Text(l10n.apiKeyGuideDialogTitle, style: TextStyle(color: p.textPrimary)),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TabBar(
                  labelColor: p.primary,
                  unselectedLabelColor: p.textMuted,
                  indicatorColor: p.primary,
                  labelStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                  unselectedLabelStyle: const TextStyle(fontSize: 13.5),
                  tabs: [
                    Tab(text: l10n.apiKeyGuideTabRecommended),
                    Tab(text: l10n.apiKeyGuideTabGeneral),
                    Tab(text: l10n.apiKeyGuideTabKorea),
                  ],
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: SingleChildScrollView(
                    child: SizedBox(
                      height: 320,
                      child: TabBarView(
                        children: [
                          _ProviderList(providers: recommended, palette: p),
                          _ProviderList(providers: general, palette: p),
                          _ProviderList(providers: korea, palette: p),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.commonClose, style: TextStyle(color: p.textMuted)),
            ),
          ],
        ),
      );
    },
  );
}

class _ProviderList extends StatelessWidget {
  const _ProviderList({required this.providers, required this.palette});

  final List<_ApiKeyProviderLink> providers;
  final ColorPalette palette;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: providers.length,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (context, index) => _ProviderTile(provider: providers[index], palette: palette),
    );
  }
}

class _ProviderTile extends StatelessWidget {
  const _ProviderTile({required this.provider, required this.palette});

  final _ApiKeyProviderLink provider;
  final ColorPalette palette;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.surfaceAlt,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  provider.name,
                  style: TextStyle(color: palette.textPrimary, fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
              OutlinedButton(
                onPressed: () => launchUrl(Uri.parse(provider.url), mode: LaunchMode.externalApplication),
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.primary,
                  side: BorderSide(color: palette.primary),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  minimumSize: const Size(0, 32),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(l10n.apiKeyGuideOpenButton, style: const TextStyle(fontSize: 12.5)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(provider.description, style: TextStyle(color: palette.textSecondary, fontSize: 12.5, height: 1.4)),
          if (provider.referralNote != null) ...[
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.redeem_outlined, size: 14, color: palette.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    provider.referralNote!,
                    style: TextStyle(color: palette.primary, fontSize: 12, fontWeight: FontWeight.w600, height: 1.4),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
