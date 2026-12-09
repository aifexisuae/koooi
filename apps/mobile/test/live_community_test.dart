import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/app/providers.dart';
import 'package:koooi/data/community_api.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

class FakeCommunityApi implements CommunityApi {
  final likes = <(String, bool)>[];
  final added = <(String, String)>[];
  final reports = <(String, String, String)>[];
  final blocks = <(String, String)>[];
  final stories = <(String, String)>[];
  var blocked = false;

  FeedPost get _post => FeedPost(
    id: 'a1',
    kind: 'catch',
    authorName: 'Ravi',
    districtName: 'Ernakulam',
    speciesName: 'Pearl spot',
    body: 'Morning at the backwater',
    weightG: 450,
    likes: 2,
    comments: 0,
    createdAt: DateTime.utc(2026, 12, 7, 2),
  );

  @override
  Future<List<FeedPost>> feed(String locale, {bool following = false}) async =>
      blocked ? const [] : [_post];

  @override
  Future<Map<String, String>> photoUrls(List<String> paths) async => const {};

  @override
  Future<void> setLike(String postId, bool on) async => likes.add((postId, on));

  @override
  Future<void> setFollow(String postId, bool on) async {}

  @override
  Future<List<FeedComment>> comments(String postId) async => [
    for (final (i, c) in added.indexed)
      FeedComment(
        id: 'c$i',
        body: c.$2,
        isMine: true,
        createdAt: DateTime.utc(2026, 12, 7, 3),
      ),
  ];

  @override
  Future<void> addComment(String postId, String body) async =>
      added.add((postId, body));

  @override
  Future<void> report(String kind, String id, String reason) async =>
      reports.add((kind, id, reason));

  @override
  Future<void> block(String kind, String id) async {
    blocks.add((kind, id));
    blocked = true;
  }

  @override
  Future<void> publishStory(
    String body,
    String regionCode,
    String locale,
  ) async => stories.add((body, regionCode));

  @override
  Future<List<DistrictChoice>> districts(String locale) async => [
    (code: 'IN-KL-EKM', name: 'Ernakulam'),
  ];
}

void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  Future<FakeCommunityApi> open(WidgetTester tester) async {
    final api = FakeCommunityApi();
    await pumpKoooi(
      tester,
      overrides: [
        communityApiProvider.overrideWithValue(api),
        liveCommunityProvider.overrideWithValue(true),
      ],
    );
    await tester.tap(find.byIcon(Icons.forum_outlined));
    await settle(tester);
    return api;
  }

  testWidgets('live feed: like, comment, report, block', (tester) async {
    final api = await open(tester);
    expect(find.byKey(const Key('liveCommunity')), findsOneWidget);
    expect(find.byKey(const Key('livePost-a1')), findsOneWidget);
    expect(find.textContaining('Pearl spot'), findsOneWidget);

    await tester.tap(find.byKey(const Key('like-a1')));
    await settle(tester);
    expect(api.likes, [('a1', true)]);
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.byKey(const Key('comments-a1')));
    await settle(tester);
    expect(find.text('No comments yet.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('commentText')), 'Nice one');
    await tester.tap(find.byKey(const Key('commentSend')));
    await settle(tester);
    expect(api.added, [('a1', 'Nice one')]);
    expect(find.text('Nice one'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await settle(tester);

    await tester.tap(find.byKey(const Key('liveMenu-a1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reason-spam')));
    await settle(tester);
    expect(api.reports, [('post', 'a1', 'spam')]);

    await tester.tap(find.byKey(const Key('liveMenu-a1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block this person'));
    await settle(tester);
    expect(api.blocks, [('post', 'a1')]);
    expect(find.byKey(const Key('livePost-a1')), findsNothing);
  });

  testWidgets('guests keep the sample feed', (tester) async {
    await pumpKoooi(tester);
    await tester.tap(find.byIcon(Icons.forum_outlined));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('liveCommunity')), findsNothing);
    expect(find.byKey(const Key('post-p1')), findsOneWidget);
  });

  testWidgets('real builds ask guests to sign in instead of sample posts', (
    tester,
  ) async {
    await pumpKoooi(
      tester,
      overrides: [prototypeModeProvider.overrideWithValue(false)],
    );
    await tester.tap(find.byIcon(Icons.forum_outlined));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('post-p1')), findsNothing);
    expect(find.text('Sign in to join the community'), findsOneWidget);
  });
}
