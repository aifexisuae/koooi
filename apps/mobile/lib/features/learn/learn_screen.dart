import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/articles_api.dart';
import '../../data/data_providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/labels.dart';

/// Opens the Learn list from an app bar.
Widget learnButton(BuildContext context) => IconButton(
  key: const Key('openLearn'),
  icon: const Icon(Icons.menu_book_outlined),
  tooltip: AppLocalizations.of(context).learnTitle,
  onPressed: () => context.push('/learn'),
);

/// Published guides and articles, newest first.
class LearnScreen extends ConsumerStatefulWidget {
  const LearnScreen({super.key});

  @override
  ConsumerState<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends ConsumerState<LearnScreen> {
  List<ArticleSummary>? _items;
  bool _failed = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  Future<void> _load() async {
    final api = ref.read(articlesApiProvider);
    if (api == null) {
      setState(() => _items = const []);
      return;
    }
    try {
      final items = await api.list(
        Localizations.localeOf(context).languageCode,
      );
      if (mounted) setState(() => _items = items);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final items = _items;
    return Scaffold(
      appBar: AppBar(title: Text(l.learnTitle)),
      body: _failed
          ? Center(child: Text(l.errorGeneric))
          : items == null
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(KoooiTokens.space6),
                child: Text(l.learnEmpty, textAlign: TextAlign.center),
              ),
            )
          : ListView.separated(
              key: const Key('learnList'),
              padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
              itemCount: items.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: KoooiTokens.space3),
              itemBuilder: (context, i) {
                final a = items[i];
                return Card(
                  child: ListTile(
                    key: Key('article-${a.slug}'),
                    title: Text(a.title),
                    subtitle: Text(
                      [
                        if (a.summary != null) a.summary!,
                        fmt.dateLong(a.publishedAt.toLocal()),
                      ].join('\n'),
                    ),
                    isThreeLine: a.summary != null,
                    onTap: () => context.push('/learn/${a.slug}'),
                  ),
                );
              },
            ),
    );
  }
}

/// One article, as plain paragraphs.
class ArticleScreen extends ConsumerStatefulWidget {
  const ArticleScreen({super.key, required this.slug});
  final String slug;

  @override
  ConsumerState<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends ConsumerState<ArticleScreen> {
  Article? _article;
  bool _missing = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  Future<void> _load() async {
    final api = ref.read(articlesApiProvider);
    try {
      final a = await api?.get(
        widget.slug,
        Localizations.localeOf(context).languageCode,
      );
      if (!mounted) return;
      setState(() {
        _article = a;
        _missing = a == null;
      });
    } catch (_) {
      if (mounted) setState(() => _missing = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final a = _article;
    final theme = Theme.of(context);
    final myLocale = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(a?.title ?? l.learnTitle)),
      body: _missing
          ? Center(child: Text(l.errorGeneric))
          : a == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              key: const Key('articleBody'),
              padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
              children: [
                Text(a.title, style: theme.textTheme.headlineSmall),
                const SizedBox(height: KoooiTokens.space2),
                Text(
                  Fmt(context).dateLong(a.publishedAt.toLocal()),
                  style: theme.textTheme.bodySmall,
                ),
                if (a.locale != myLocale) ...[
                  const SizedBox(height: KoooiTokens.space3),
                  Text(l.learnFallback, style: theme.textTheme.bodySmall),
                ],
                if (a.summary != null) ...[
                  const SizedBox(height: KoooiTokens.space3),
                  Text(a.summary!, style: theme.textTheme.titleMedium),
                ],
                for (final p in a.paragraphs) ...[
                  const SizedBox(height: KoooiTokens.space3),
                  Text(p, style: theme.textTheme.bodyLarge),
                ],
              ],
            ),
    );
  }
}
