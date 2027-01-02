import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../data/community_api.dart';
import '../../data/data_providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/brand.dart';
import '../../ui/labels.dart';
import '../../ui/scenes.dart';
import '../common/app_bar_actions.dart';
import '../groups/group_ui.dart';
import '../learn/learn_screen.dart';

enum _LiveFeed { all, following, catches, stories }

/// Live community feed for signed-in members (FR-08). Likes, follows,
/// comments, reports and blocks all go to the server, which enforces the
/// rules; the screen only reflects the answer.
class LiveCommunityScreen extends ConsumerStatefulWidget {
  const LiveCommunityScreen({super.key});

  @override
  ConsumerState<LiveCommunityScreen> createState() =>
      _LiveCommunityScreenState();
}

class _LiveCommunityScreenState extends ConsumerState<LiveCommunityScreen> {
  _LiveFeed _feed = _LiveFeed.all;
  List<FeedPost>? _posts;
  Map<String, String> _photos = const {};
  bool _failed = false;

  CommunityApi get _api => ref.read(communityApiProvider)!;
  String get _locale => Localizations.localeOf(context).languageCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_posts == null && !_failed) _load();
  }

  Future<void> _load() async {
    try {
      final posts = await _api.feed(
        _locale,
        following: _feed == _LiveFeed.following,
      );
      final photos = await _api
          .photoUrls([for (final p in posts) ...p.photos])
          .catchError((_) => const <String, String>{});
      if (!mounted) return;
      setState(() {
        _posts = posts;
        _photos = photos;
        _failed = false;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  void _replace(FeedPost post) => setState(
    () => _posts = [for (final p in _posts!) p.id == post.id ? post : p],
  );

  Future<void> _like(FeedPost p) async {
    final next = p.copyWith(
      liked: !p.liked,
      likes: p.likes + (p.liked ? -1 : 1),
    );
    _replace(next);
    try {
      await _api.setLike(p.id, next.liked);
    } catch (_) {
      _replace(p);
      if (mounted) _say(AppLocalizations.of(context).errorGeneric);
    }
  }

  Future<void> _follow(FeedPost p) async {
    final l = AppLocalizations.of(context);
    try {
      await _api.setFollow(p.id, !p.following);
      setState(
        () => _posts = [
          for (final x in _posts!)
            // Every post by the same author changes together; the server
            // knows who that is, so reload rather than guess.
            x.id == p.id ? x.copyWith(following: !p.following) : x,
        ],
      );
      _say(p.following ? l.communityUnfollowed : l.communityFollowed);
      await _load();
    } catch (_) {
      _say(l.errorGeneric);
    }
  }

  Future<void> _report(String kind, String id) async {
    final l = AppLocalizations.of(context);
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
            for (final (code, label) in [
              ('spam', l.reportSpam),
              ('unsafe', l.reportUnsafe),
              ('abuse', l.reportAbuse),
              ('private_info', l.reportPrivateInfo),
              ('other', l.reportOther),
            ])
              ListTile(
                key: Key('reason-$code'),
                title: Text(label),
                onTap: () => Navigator.pop(context, code),
              ),
          ],
        ),
      ),
    );
    if (reason == null) return;
    try {
      await _api.report(kind, id, reason);
      _say(l.communityReported);
      await _load();
    } catch (_) {
      _say(l.errorGeneric);
    }
  }

  Future<void> _block(String kind, String id) async {
    final l = AppLocalizations.of(context);
    try {
      await _api.block(kind, id);
      _say(l.communityBlocked);
      await _load();
    } catch (_) {
      _say(l.errorGeneric);
    }
  }

  Future<void> _openComments(FeedPost p) async {
    final added = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _CommentsSheet(
        post: p,
        api: _api,
        onReport: (id) => _report('comment', id),
        onBlock: (id) async {
          Navigator.pop(context);
          await _block('comment', id);
        },
      ),
    );
    if ((added ?? 0) > 0) _replace(p.copyWith(comments: p.comments + added!));
  }

  Future<void> _compose() async {
    final l = AppLocalizations.of(context);
    final posted = await composeStory(context, ref);
    if (posted) {
      _say(l.communityStoryPosted);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final all = _posts ?? const <FeedPost>[];
    final posts = switch (_feed) {
      _LiveFeed.catches => all.where((p) => p.kind == 'catch').toList(),
      _LiveFeed.stories => all.where((p) => p.kind == 'story').toList(),
      _ => all,
    };
    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            key: const Key('liveCommunity'),
            padding: const EdgeInsetsDirectional.only(
              bottom: KoooiTokens.space8,
            ),
            children: [
              SceneHeader(
                title: l.tabCommunity,
                actions: [
                  learnButton(context),
                  ...commonAppBarActions(context),
                ],
                scene: SeaScenePainter(context.palette),
                sceneHeight: 84,
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  KoooiTokens.space4,
                  KoooiTokens.space3,
                  KoooiTokens.space4,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton.icon(
                      key: const Key('composeStory'),
                      style: FilledButton.styleFrom(
                        backgroundColor: context.palette.accent,
                        foregroundColor: KoooiTokens.colorNeutral900,
                        minimumSize: const Size.fromHeight(
                          KoooiTokens.touchTargetMin,
                        ),
                      ),
                      onPressed: _compose,
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(l.newPost),
                    ),
                    const SizedBox(height: KoooiTokens.space3),
                    Card(
                      child: ListTile(
                        leading: const ToneTile(
                          Icons.emoji_events_outlined,
                          TileTone.sun,
                        ),
                        title: Text(l.clubsAndEvents),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/events'),
                      ),
                    ),
                    if (groupsOn(ref)) ...[
                      const SizedBox(height: KoooiTokens.space3),
                      Card(
                        child: ListTile(
                          key: const Key('openGroups'),
                          leading: const ToneTile(
                            Icons.groups_outlined,
                            TileTone.aqua,
                          ),
                          title: Text(l.groupsTitle),
                          subtitle: Text(l.groupsTileSubtitle),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push('/groups'),
                        ),
                      ),
                    ],
                    const SizedBox(height: KoooiTokens.space3),
                    Wrap(
                      spacing: KoooiTokens.space2,
                      children: [
                        for (final (f, label) in [
                          (_LiveFeed.all, l.feedAll),
                          (_LiveFeed.following, l.feedFollowing),
                          (_LiveFeed.catches, l.feedCatches),
                          (_LiveFeed.stories, l.feedStories),
                        ])
                          ChoiceChip(
                            label: Text(label),
                            selected: _feed == f,
                            onSelected: (_) {
                              final reload =
                                  (f == _LiveFeed.following) !=
                                  (_feed == _LiveFeed.following);
                              setState(() => _feed = f);
                              if (reload) _load();
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: KoooiTokens.space3),
                    if (_failed)
                      EmptyState(title: l.errorGeneric)
                    else if (_posts == null)
                      const Center(child: CircularProgressIndicator())
                    else if (posts.isEmpty)
                      EmptyState(title: l.feedEmpty),
                    for (final p in posts)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          bottom: KoooiTokens.space3,
                        ),
                        child: _LivePostCard(
                          post: p,
                          photoUrls: [
                            for (final x in p.photos)
                              if (_photos[x] != null) _photos[x]!,
                          ],
                          onLike: () => _like(p),
                          onComments: () => _openComments(p),
                          onFollow: () => _follow(p),
                          onReport: () => _report('post', p.id),
                          onBlock: () => _block('post', p.id),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LivePostCard extends StatelessWidget {
  const _LivePostCard({
    required this.post,
    required this.photoUrls,
    required this.onLike,
    required this.onComments,
    required this.onFollow,
    required this.onReport,
    required this.onBlock,
  });
  final FeedPost post;
  final List<String> photoUrls;
  final VoidCallback onLike;
  final VoidCallback onComments;
  final VoidCallback onFollow;
  final VoidCallback onReport;
  final VoidCallback onBlock;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final author = post.authorName ?? l.communityAnonymous;
    final facts = [
      if (post.weightG != null) '${fmt.number(post.weightG! / 1000)} kg',
      if (post.lengthMm != null) '${fmt.number(post.lengthMm! / 10)} cm',
      if (post.released) l.released,
    ];
    return Card(
      key: Key('livePost-${post.id}'),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: context.palette.aqua100,
              child: Text(author.characters.first),
            ),
            title: Text(author),
            subtitle: Text(
              '${post.districtName} · ${fmt.dateTime(post.createdAt.toLocal())}',
            ),
            trailing: post.isMine
                ? null
                : PopupMenuButton<int>(
                    key: Key('liveMenu-${post.id}'),
                    onSelected: (v) => switch (v) {
                      0 => onFollow(),
                      1 => onReport(),
                      _ => onBlock(),
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 0,
                        child: Text(
                          post.following
                              ? l.communityUnfollow
                              : l.communityFollow,
                        ),
                      ),
                      PopupMenuItem(value: 1, child: Text(l.postReport)),
                      PopupMenuItem(
                        value: 2,
                        child: Text(l.communityBlockAuthor),
                      ),
                    ],
                  ),
          ),
          for (final u in photoUrls)
            Image.network(
              u,
              fit: BoxFit.cover,
              width: double.infinity,
              height: 220,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          Padding(
            padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (post.speciesName != null)
                  Text(
                    [post.speciesName!, ...facts].join(' · '),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                if (post.body != null) ...[
                  const SizedBox(height: KoooiTokens.space2),
                  Text(post.body!),
                ],
                const SizedBox(height: KoooiTokens.space2),
                Row(
                  children: [
                    TextButton.icon(
                      key: Key('like-${post.id}'),
                      onPressed: onLike,
                      icon: Icon(
                        post.liked ? Icons.favorite : Icons.favorite_border,
                        color: post.liked ? KoooiTokens.danger : null,
                      ),
                      label: Text('${post.likes}'),
                    ),
                    const SizedBox(width: KoooiTokens.space2),
                    Flexible(
                      child: TextButton.icon(
                        key: Key('comments-${post.id}'),
                        onPressed: onComments,
                        icon: const Icon(Icons.mode_comment_outlined, size: 20),
                        label: Text(l.postComments(post.comments)),
                      ),
                    ),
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

/// Comments for one post, with a box to add one. Pops with the number of
/// comments added.
class _CommentsSheet extends StatefulWidget {
  const _CommentsSheet({
    required this.post,
    required this.api,
    required this.onReport,
    required this.onBlock,
  });
  final FeedPost post;
  final CommunityApi api;
  final void Function(String commentId) onReport;
  final void Function(String commentId) onBlock;

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  final _text = TextEditingController();
  List<FeedComment>? _comments;
  int _added = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final list = await widget.api
        .comments(widget.post.id)
        .catchError((_) => const <FeedComment>[]);
    if (mounted) setState(() => _comments = list);
  }

  Future<void> _send() async {
    final body = _text.text.trim();
    if (body.isEmpty) return;
    setState(() => _busy = true);
    try {
      await widget.api.addComment(widget.post.id, body);
      _text.clear();
      _added++;
      await _reload();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).errorGeneric)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_added);
      },
      child: Padding(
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
            Text(
              l.communityComments,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: KoooiTokens.space2),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.45,
              ),
              child: _comments == null
                  ? const Center(child: CircularProgressIndicator())
                  : _comments!.isEmpty
                  ? Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        vertical: KoooiTokens.space4,
                      ),
                      child: Text(l.communityNoComments),
                    )
                  : ListView(
                      shrinkWrap: true,
                      children: [
                        for (final c in _comments!)
                          ListTile(
                            key: Key('comment-${c.id}'),
                            contentPadding: EdgeInsetsDirectional.zero,
                            title: Text(c.body),
                            subtitle: Text(
                              '${c.authorName ?? l.communityAnonymous} · ${fmt.dateTime(c.createdAt.toLocal())}',
                            ),
                            trailing: c.isMine
                                ? null
                                : PopupMenuButton<int>(
                                    onSelected: (v) => v == 0
                                        ? widget.onReport(c.id)
                                        : widget.onBlock(c.id),
                                    itemBuilder: (context) => [
                                      PopupMenuItem(
                                        value: 0,
                                        child: Text(l.postReport),
                                      ),
                                      PopupMenuItem(
                                        value: 1,
                                        child: Text(l.communityBlockAuthor),
                                      ),
                                    ],
                                  ),
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: KoooiTokens.space2),
            TextField(
              key: const Key('commentText'),
              controller: _text,
              maxLength: 1000,
              minLines: 1,
              maxLines: 4,
              decoration: InputDecoration(hintText: l.communityCommentHint),
            ),
            FilledButton(
              key: const Key('commentSend'),
              onPressed: _busy ? null : _send,
              child: Text(l.communityCommentSend),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens the box for writing a story, starting with [text]. True once posted.
Future<bool> composeStory(
  BuildContext context,
  WidgetRef ref, {
  String text = '',
  String? note,
}) async {
  final api = ref.read(communityApiProvider);
  if (api == null) return false;
  final posted = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _ComposeSheet(
      api: api,
      locale: Localizations.localeOf(context).languageCode,
      hereDistrict: ref.read(locatedDistrictProvider).value?.code,
      text: text,
      note: note,
    ),
  );
  return posted ?? false;
}

/// A text story for one district's feed.
class _ComposeSheet extends StatefulWidget {
  const _ComposeSheet({
    required this.api,
    required this.locale,
    this.hereDistrict,
    this.text = '',
    this.note,
  });
  final CommunityApi api;
  final String locale;

  /// District the phone is in, preselected when it is in the list.
  final String? hereDistrict;

  /// What the text box starts with.
  final String text;

  /// Said above the button, such as what stays private.
  final String? note;

  @override
  State<_ComposeSheet> createState() => _ComposeSheetState();
}

class _ComposeSheetState extends State<_ComposeSheet> {
  late final _text = TextEditingController(text: widget.text);
  List<DistrictChoice>? _districts;
  String? _district;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    widget.api
        .districts(widget.locale)
        .then((d) {
          if (!mounted) return;
          setState(() {
            _districts = d;
            final here = widget.hereDistrict;
            if (_district == null && d.any((c) => c.code == here)) {
              _district = here;
            }
          });
        })
        .catchError((_) {
          if (mounted) setState(() => _districts = const []);
        });
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    final body = _text.text.trim();
    if (body.length < 3 || _district == null) return;
    setState(() => _busy = true);
    try {
      await widget.api.publishStory(body, _district!, widget.locale);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).errorGeneric)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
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
          DropdownButtonFormField<String>(
            key: const Key('storyDistrict'),
            initialValue: _district,
            decoration: InputDecoration(labelText: l.communityDistrict),
            items: [
              for (final d in _districts ?? const <DistrictChoice>[])
                DropdownMenuItem(value: d.code, child: Text(d.name)),
            ],
            onChanged: (v) => setState(() => _district = v),
          ),
          const SizedBox(height: KoooiTokens.space3),
          TextField(
            key: const Key('storyText'),
            controller: _text,
            maxLines: 4,
            maxLength: 2000,
            decoration: InputDecoration(hintText: l.newPostHint),
            onChanged: (_) => setState(() {}),
          ),
          if (widget.note != null) ...[
            const SizedBox(height: KoooiTokens.space2),
            Text(widget.note!, style: Theme.of(context).textTheme.bodySmall),
          ],
          const SizedBox(height: KoooiTokens.space3),
          FilledButton(
            key: const Key('storyPost'),
            onPressed:
                _busy || _district == null || _text.text.trim().length < 3
                ? null
                : _post,
            child: Text(l.postAction),
          ),
        ],
      ),
    );
  }
}
