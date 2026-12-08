import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/brand.dart';

class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const HeroGradient(),
        title: Text(title),
        actions: [
          const LanguageMenu(),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: l.account,
            onPressed: () => context.push('/account'),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l.comingSoon,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(l.comingSoonBody, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class LanguageMenu extends ConsumerWidget {
  const LanguageMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return PopupMenuButton<Locale>(
      icon: const Icon(Icons.translate),
      tooltip: l.language,
      onSelected: (locale) =>
          ref.read(localeProvider.notifier).setLocale(locale),
      itemBuilder: (context) => [
        for (final (locale, name) in [
          (const Locale('ml'), l.languageMalayalam),
          (const Locale('en'), l.languageEnglish),
          (const Locale('hi'), l.languageHindi),
          (const Locale('ar'), l.languageArabic),
        ])
          PopupMenuItem(value: locale, child: Text(name)),
      ],
    );
  }
}
