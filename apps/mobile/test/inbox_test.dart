import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/notifications_api.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

class FakeNotificationsApi implements NotificationsApi {
  var read = false;
  final prefsSet = <(String, bool)>[];

  @override
  Future<List<InboxItem>> inbox() async => [
    InboxItem(
      id: 'n1',
      kind: 'like',
      count: 3,
      read: read,
      createdAt: DateTime.utc(2026, 12, 7, 2),
    ),
    InboxItem(
      id: 'n2',
      kind: 'follow',
      read: true,
      createdAt: DateTime.utc(2026, 12, 6, 2),
    ),
  ];

  @override
  Future<void> markAllRead() async => read = true;

  @override
  Future<Map<String, bool>> prefs() async => {
    'social': true,
    'moderation': true,
  };

  @override
  Future<void> setPref(String category, bool enabled) async =>
      prefsSet.add((category, enabled));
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

    await tester.tap(find.byKey(const Key('markAllRead')));
    await settle(tester);
    expect(api.read, isTrue);
    expect(find.byKey(const Key('markAllRead')), findsNothing);

    await tester.tap(find.byKey(const Key('prefSocial')));
    await settle(tester);
    expect(api.prefsSet, [('social', false)]);
  });

  testWidgets('inbox without a backend shows the empty note', (tester) async {
    await pumpKoooi(tester, route: '/notifications');
    await settle(tester);
    expect(find.textContaining('Nothing new.'), findsOneWidget);
  });
}
