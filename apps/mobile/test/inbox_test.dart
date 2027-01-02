import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/notifications_api.dart';
import 'package:koooi/data/push_messaging.dart';
import 'package:koooi/features/notifications/push_controller.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

class FakeNotificationsApi implements NotificationsApi {
  FakeNotificationsApi({this.reminders = false});
  final bool reminders;
  var read = false;
  final readIds = <String>[];
  final prefsSet = <(String, bool)>[];
  final registered = <(String, String)>[];
  final unregistered = <String>[];

  @override
  Future<List<InboxItem>> inbox() async => [
    if (reminders) ...[
      InboxItem(
        id: 'r1',
        kind: 'tide_window',
        payload: const {'start': '05:15', 'end': '07:15'},
        createdAt: DateTime.utc(2026, 12, 7, 3),
        read: readIds.contains('r1'),
      ),
      InboxItem(
        id: 'r2',
        kind: 'gear_due',
        payload: const {
          'count': 2,
          'items': [
            {'gear': 'Stradic', 'task': 'Reel cleaning'},
            {'gear': 'Stradic', 'task': null},
          ],
        },
        createdAt: DateTime.utc(2026, 12, 7, 3),
        read: readIds.contains('r2'),
      ),
      InboxItem(
        id: 'r3',
        kind: 'event_tomorrow',
        eventId: 'e1',
        subject: 'Vypin Anglers',
        payload: const {'time': '06:30'},
        createdAt: DateTime.utc(2026, 12, 7, 3),
        read: true,
      ),
      InboxItem(
        id: 'r4',
        kind: 'advisory',
        subject: 'Rough sea',
        payload: const {'severity': 'danger'},
        createdAt: DateTime.utc(2026, 12, 7, 3),
        read: true,
      ),
    ],
    InboxItem(
      id: 'n1',
      kind: 'like',
      count: 3,
      read: read,
      createdAt: DateTime.utc(2026, 12, 7, 2),
    ),
    InboxItem(
      id: 'n3',
      kind: 'removed',
      read: true,
      createdAt: DateTime.utc(2026, 12, 6, 3),
    ),
    InboxItem(
      id: 'n2',
      kind: 'follow',
      read: true,
      createdAt: DateTime.utc(2026, 12, 6, 2),
    ),
  ];

  @override
  Future<int> unreadCount() async => read ? 0 : 4;

  @override
  Future<void> markAllRead() async => read = true;

  @override
  Future<void> markRead(String id) async => readIds.add(id);

  @override
  Future<Map<String, bool>> prefs() async => {
    'social': true,
    'moderation': true,
    'tides': true,
    'gear': true,
    'clubs': true,
    'advisories': true,
  };

  @override
  Future<void> setPref(String category, bool enabled) async =>
      prefsSet.add((category, enabled));

  @override
  Future<void> registerToken(String token, String platform) async =>
      registered.add((token, platform));

  @override
  Future<void> unregisterToken(String token) async => unregistered.add(token);

  final appeals = <(String, String)>[];

  @override
  Future<List<Removal>> removals() async => [
    Removal(
      id: 'm1',
      reason: 'Spam',
      excerpt: 'Big catch today',
      canAppeal: appeals.isEmpty,
      appealState: appeals.isEmpty ? null : 'open',
    ),
  ];

  @override
  Future<void> appeal(String removalId, String body) async {
    if (body.length < 10) throw Exception('too short');
    appeals.add((removalId, body));
  }
}

class FakePush implements PushMessaging {
  FakePush({this.allow = true});
  final bool allow;
  var asked = 0;
  final notes = StreamController<PushNote>.broadcast();

  @override
  String get platform => 'android';

  @override
  Future<String?> enable() async {
    asked++;
    return allow ? 'device-token-abcdefghijklmnopqrstuvwxyz' : null;
  }

  @override
  Future<String?> currentToken() async =>
      allow ? 'device-token-abcdefghijklmnopqrstuvwxyz' : null;

  @override
  Stream<String> get tokenRefresh => const Stream.empty();

  @override
  Stream<PushNote> get foreground => notes.stream;

  @override
  Stream<String?> get opened => const Stream.empty();
}

void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  testWidgets('inbox lists, marks read and saves switches', (tester) async {
    final api = FakeNotificationsApi();
    await pumpKoooi(
      tester,
      route: '/notifications',
      overrides: [notificationsApiProvider.overrideWithValue(api)],
    );
    await settle(tester);
    expect(find.text('3 people liked your post.'), findsOneWidget);
    expect(find.text('Someone started following you.'), findsOneWidget);
    expect(find.byKey(const Key('prefTides')), findsNothing);

    await tester.tap(find.byKey(const Key('markAllRead')));
    await settle(tester);
    expect(api.read, isTrue);
    expect(find.byKey(const Key('markAllRead')), findsNothing);

    await tester.tap(find.byKey(const Key('prefSocial')));
    await settle(tester);
    expect(api.prefsSet, [('social', false)]);
  });

  testWidgets('a removed post is appealed on the phone', (tester) async {
    final api = FakeNotificationsApi();
    await pumpKoooi(
      tester,
      route: '/notifications',
      overrides: [notificationsApiProvider.overrideWithValue(api)],
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('inbox-n3')));
    await settle(tester);
    expect(find.text('Reason: Spam'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('appeal-m1')), 'short');
    await tester.tap(find.byKey(const Key('appealSend-m1')));
    await settle(tester);
    expect(api.appeals, isEmpty);
    expect(find.textContaining('could not be sent'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('appeal-m1')),
      'This was my own catch.',
    );
    await tester.tap(find.byKey(const Key('appealSend-m1')));
    await settle(tester);
    expect(api.appeals, [('m1', 'This was my own catch.')]);
    expect(find.text('Appeal under review'), findsOneWidget);
    expect(find.byKey(const Key('appealSend-m1')), findsNothing);
  });

  testWidgets('inbox without a backend shows the empty note', (tester) async {
    await pumpKoooi(tester, route: '/notifications');
    await settle(tester);
    expect(find.textContaining('Nothing new.'), findsOneWidget);
  });

  testWidgets('with push on, reminders read well and get switches', (
    tester,
  ) async {
    final api = FakeNotificationsApi(reminders: true);
    await pumpKoooi(
      tester,
      route: '/notifications',
      overrides: [
        notificationsApiProvider.overrideWithValue(api),
        enabledFlagsProvider.overrideWith(
          (ref) async => {'notifications.push'},
        ),
      ],
    );
    await settle(tester);
    expect(
      find.text(
        'Good fishing window tomorrow, 05:15 to 07:15: the tide turns while '
        'wind and swell stay calm.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('2 gear tasks need attention: Reel cleaning, Line on Stradic'),
      findsOneWidget,
    );
    expect(
      find.text('Vypin Anglers has an event tomorrow at 06:30.'),
      findsOneWidget,
    );
    expect(find.text('Safety warning: Rough sea'), findsOneWidget);

    // Opening a reminder marks it read.
    await tester.tap(find.byKey(const Key('inbox-r1')));
    await settle(tester);
    expect(api.readIds, ['r1']);

    await tester.scrollUntilVisible(
      find.byKey(const Key('prefAdvisories')),
      200,
    );
    await tester.tap(find.byKey(const Key('prefTides')));
    await settle(tester);
    expect(api.prefsSet, [('tides', false)]);
  });

  testWidgets('the bell shows unread notifications to members only', (
    tester,
  ) async {
    final api = FakeNotificationsApi();
    await pumpKoooi(
      tester,
      route: '/map',
      overrides: [
        notificationsApiProvider.overrideWithValue(api),
        signedInUidProvider.overrideWithValue('u1'),
      ],
    );
    await settle(tester);
    expect(find.byKey(const Key('notificationBell')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('notificationBell')),
        matching: find.text('4'),
      ),
      findsOneWidget,
    );
  });

  test('push registers this device once signed in with the flag on', () async {
    final api = FakeNotificationsApi();
    final push = FakePush();
    final container = ProviderContainer(
      overrides: [
        notificationsApiProvider.overrideWithValue(api),
        pushMessagingProvider.overrideWithValue(push),
        signedInUidProvider.overrideWithValue('u1'),
        enabledFlagsProvider.overrideWith(
          (ref) async => {'notifications.push'},
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(pushControllerProvider, (_, _) {});
    await container.read(enabledFlagsProvider.future);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(push.asked, 1);
    expect(api.registered, [
      ('device-token-abcdefghijklmnopqrstuvwxyz', 'android'),
    ]);

    push.notes.add(const PushNote(title: 'Koooi', body: 'Hello'));
    await Future<void>.delayed(Duration.zero);
    expect(container.read(pushControllerProvider)?.body, 'Hello');

    await container.read(pushControllerProvider.notifier).forget();
    expect(api.unregistered, ['device-token-abcdefghijklmnopqrstuvwxyz']);
  });

  test('push is not asked for while the flag is off or for guests', () async {
    for (final (uid, flags) in [
      ('u1', <String>{}),
      (null, {'notifications.push'}),
    ]) {
      final api = FakeNotificationsApi();
      final push = FakePush();
      final container = ProviderContainer(
        overrides: [
          notificationsApiProvider.overrideWithValue(api),
          pushMessagingProvider.overrideWithValue(push),
          signedInUidProvider.overrideWithValue(uid),
          enabledFlagsProvider.overrideWith((ref) async => flags),
        ],
      );
      container.listen(pushControllerProvider, (_, _) {});
      await container.read(enabledFlagsProvider.future);
      await Future<void>.delayed(Duration.zero);
      expect(push.asked, 0);
      expect(api.registered, isEmpty);
      container.dispose();
    }
  });
}
