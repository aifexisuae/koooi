import '../../app/palette.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/data_providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../account/sign_in_gate.dart';
import '../../prototype/models.dart';
import '../../prototype/sample_data.dart';
import '../../ui/labels.dart';
import '../../ui/widgets.dart';
import '../common/app_bar_actions.dart';
import '../learn/learn_screen.dart';
import '../../ui/brand.dart';
import 'live_community.dart';

enum _Feed { all, nearMe, catches, questions }

/// Community (FR-08): feeds, catch and story posts, reactions, comments,
/// report and block, and the entry point to clubs and events (FR-09).
/// Signed-in members get the live feed once the community.posts flag is
/// on; everyone else sees the sample feed.
class CommunityScreen extends ConsumerWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(liveCommunityProvider)) return const LiveCommunityScreen();
    // Real builds never show sample posts as if they were real: guests are
    // asked to sign in (the prototype keeps its labelled sample feed).
    return SignInGate(
      title: AppLocalizations.of(context).tabCommunity,
      promptTitle: (l) => l.signInToCommunity,
      promptBody: (l) => l.signInToCommunityBody,
      child: const _SampleCommunity(),
    );
  }
}

class _SampleCommunity extends StatefulWidget {
  const _SampleCommunity();

  @override
  State<_SampleCommunity> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<_SampleCommunity> {
  _Feed _feed = _Feed.all;
  final _liked = <String>{};
  final _blocked = <String>{};

  List<Post> get _posts => SampleData.posts.where((p) {
    if (_blocked.contains(p.author)) return false;
    return switch (_feed) {
      _Feed.all => true,
      _Feed.nearMe => p.district.en == SampleConditions.homeDistrict.en,
      _Feed.catches => p.speciesId != null,
      _Feed.questions => p.speciesId == null,
    };
  }).toList();

  void _block(Post p) {
    final l = AppLocalizations.of(context);
    setState(() => _blocked.add(p.author));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l.blockedUser(p.author)),
        action: SnackBarAction(
          label: l.undo,
          onPressed: () => setState(() => _blocked.remove(p.author)),
        ),
      ),
    );
  }

  Future<void> _report() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final reason = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                l.postReportTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final r in [l.reportSpam, l.reportUnsafe, l.reportAbuse])
              ListTile(title: Text(r), onTap: () => Navigator.pop(context, r)),
          ],
        ),
      ),
    );
    if (reason != null) {
      messenger.showSnackBar(SnackBar(content: Text(l.reportSent)));
    }
  }

  Future<void> _compose() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final posted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsetsDirectional.only(
          start: KoooiTokens.space4,
          end: KoooiTokens.space4,
          top: KoooiTokens.space4,
          bottom: MediaQuery.viewInsetsOf(context).bottom + KoooiTokens.space4,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.newPost, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: KoooiTokens.space3),
            TextField(
              maxLines: 4,
              decoration: InputDecoration(hintText: l.newPostHint),
            ),
            const SizedBox(height: KoooiTokens.space3),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.postAction),
            ),
          ],
        ),
      ),
    );
    if (posted ?? false) {
      messenger.showSnackBar(SnackBar(content: Text(l.postPrototype)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final posts = _posts;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const HeroGradient(),
        title: Text(l.tabCommunity),
        actions: [learnButton(context), ...commonAppBarActions(context)],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: _compose,
        icon: const Icon(Icons.edit_outlined),
        label: Text(l.newPost),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          KoooiTokens.space4,
          KoooiTokens.space2,
          KoooiTokens.space4,
          96,
        ),
        children: [
          Card(
            color: context.palette.blue100,
            child: ListTile(
              leading: const Icon(Icons.emoji_events_outlined),
              title: Text(l.clubsAndEvents),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/events'),
            ),
          ),
          const SizedBox(height: KoooiTokens.space3),
          Wrap(
            spacing: KoooiTokens.space2,
            children: [
              for (final (f, label) in [
                (_Feed.all, l.feedAll),
                (_Feed.nearMe, l.feedNearMe),
                (_Feed.catches, l.feedCatches),
                (_Feed.questions, l.feedQuestions),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _feed == f,
                  onSelected: (_) => setState(() => _feed = f),
                ),
            ],
          ),
          const SizedBox(height: KoooiTokens.space3),
          if (posts.isEmpty) EmptyState(title: l.feedEmpty),
          for (final p in posts)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                bottom: KoooiTokens.space3,
              ),
              child: _PostCard(
                post: p,
                liked: _liked.contains(p.id),
                onLike: () => setState(
                  () => _liked.contains(p.id)
                      ? _liked.remove(p.id)
                      : _liked.add(p.id),
                ),
                onReport: _report,
                onBlock: () => _block(p),
              ),
            ),
        ],
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({
    required this.post,
    required this.liked,
    required this.onLike,
    required this.onReport,
    required this.onBlock,
  });
  final Post post;
  final bool liked;
  final VoidCallback onLike;
  final VoidCallback onReport;
  final VoidCallback onBlock;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final fmt = Fmt(context);
    final species = post.speciesId == null
        ? null
        : SampleData.speciesById(post.speciesId!);
    return Card(
      key: Key('post-${post.id}'),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: context.palette.aqua100,
              child: Text(post.author.characters.first),
            ),
            title: Text(post.author),
            subtitle: Text(
              '${post.district.of(locale)} · ${fmt.dateTime(post.postedAt)}',
            ),
            trailing: PopupMenuButton<int>(
              key: Key('menu-${post.id}'),
              onSelected: (v) => v == 0 ? onReport() : onBlock(),
              itemBuilder: (context) => [
                PopupMenuItem(value: 0, child: Text(l.postReport)),
                PopupMenuItem(value: 1, child: Text(l.postBlock(post.author))),
              ],
            ),
          ),
          if (species != null) SamplePhoto(species: species, icon: 64),
          Padding(
            padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (species != null) ...[
                  SpeciesNames(species: species, dense: true),
                  const SizedBox(height: KoooiTokens.space2),
                ],
                Text(post.body.of(locale)),
                const SizedBox(height: KoooiTokens.space2),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: onLike,
                      icon: Icon(
                        liked ? Icons.favorite : Icons.favorite_border,
                        color: liked ? KoooiTokens.danger : null,
                      ),
                      label: Text('${post.reactions + (liked ? 1 : 0)}'),
                    ),
                    const SizedBox(width: KoooiTokens.space2),
                    const Icon(Icons.mode_comment_outlined, size: 20),
                    const SizedBox(width: KoooiTokens.space1),
                    Flexible(child: Text(l.postComments(post.comments))),
                    const Spacer(),
                    const SampleBadge(),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
