import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/data/checklist_api.dart';
import 'package:koooi/features/account/account_providers.dart';
import 'package:koooi/features/account/auth_repository.dart';
import 'package:koooi/features/trip/checklist_screens.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

/// S14-02 pre-trip checklists against an in-memory fake of the RPCs.
class FakeChecklistApi implements ChecklistApi {
  final sessions = <String, ChecklistSession>{};
  final started = <(String, String?)>[];

  static final shore = ChecklistTemplate.fromJson({
    'id': 't-shore',
    'name': 'Shore fishing',
    'name_ml': 'കരയിൽ നിന്നുള്ള ചൂണ്ടയിടൽ',
    'fishing_type': 'shore',
    'items': [
      {'id': 'bait', 'label_en': 'Bait or lures', 'label_ml': 'ഇര'},
      {'id': 'water', 'label_en': 'Drinking water', 'default_checked': true},
    ],
  });

  @override
  Future<List<ChecklistTemplate>> templates() async => [shore];

  @override
  Future<List<ChecklistSession>> recent() async => sessions.values.toList();

  @override
  Future<ChecklistSession?> session(String id) async => sessions[id];

  @override
  Future<String> start(String templateId, {String? tripNote}) async {
    started.add((templateId, tripNote));
    final id = 's${sessions.length + 1}';
    sessions[id] = ChecklistSession(
      id: id,
      templateName: shore.names['en']!,
      tripNote: tripNote == null || tripNote.isEmpty ? null : tripNote,
      items: shore.items,
      createdAt: DateTime(2026, 12, 7, 5),
    );
    return id;
  }

  @override
  Future<List<ChecklistItem>> setItem(
    String sessionId,
    String itemId,
    bool checked,
  ) async {
    final s = sessions[sessionId]!;
    final items = [
      for (final i in s.items) i.id == itemId ? i.withChecked(checked) : i,
    ];
    sessions[sessionId] = s.copyWith(items: items);
    return items;
  }

  @override
  Future<DateTime> complete(String sessionId) async {
    final at = DateTime(2026, 12, 7, 5, 30);
    sessions[sessionId] = sessions[sessionId]!.copyWith(completedAt: at);
    return at;
  }

  @override
  Future<void> delete(String sessionId) async => sessions.remove(sessionId);
}

void main() {
  const user = AuthUser(id: 'u1', email: 'a@example.test');

  test('items read labels with English fallback and template defaults', () {
    final t = FakeChecklistApi.shore;
    expect(t.name('ml'), 'കരയിൽ നിന്നുള്ള ചൂണ്ടയിടൽ');
    expect(t.name('hi'), 'Shore fishing');
    expect(t.items.first.label('ml'), 'ഇര');
    expect(t.items.last.label('ar'), 'Drinking water');
    expect(t.items.last.checked, isTrue);
  });

  testWidgets('Today starts a checklist, ticks items and heads out', (
    tester,
  ) async {
    final api = FakeChecklistApi();
    await pumpKoooi(
      tester,
      overrides: [
        checklistApiProvider.overrideWithValue(api),
        authUserProvider.overrideWith((ref) => Stream.value(user)),
      ],
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('startChecklist')),
      200,
      // The page, not the tide picture that scrolls sideways in it.
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('startChecklist')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('checklistStart')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('checklistNote')), 'Kochi');
    await tester.tap(find.byKey(const Key('template-t-shore')));
    await tester.pumpAndSettle();
    expect(api.started.single, ('t-shore', 'Kochi'));
    expect(find.text('1 of 2 ready'), findsOneWidget);

    await tester.tap(find.byKey(const Key('item-bait')));
    await tester.pumpAndSettle();
    expect(find.text('2 of 2 ready'), findsOneWidget);
    expect(api.sessions['s1']!.done, 2);

    await tester.tap(find.byKey(const Key('headOut')));
    await tester.pumpAndSettle();
    expect(api.sessions['s1']!.completedAt, isNotNull);
    expect(find.byKey(const Key('checklistDone')), findsOneWidget);
    expect(find.byKey(const Key('headOut')), findsNothing);
  });

  testWidgets('guests are asked to sign in', (tester) async {
    await pumpKoooi(
      tester,
      route: '/checklist',
      overrides: [checklistApiProvider.overrideWithValue(FakeChecklistApi())],
    );
    expect(find.text('Sign in to use trip checklists'), findsOneWidget);
    expect(find.byKey(const Key('checklistStart')), findsNothing);
  });

  testWidgets('recent checklists list and open from Account', (tester) async {
    final api = FakeChecklistApi();
    await api.start('t-shore', tripNote: 'Vypin');
    await pumpKoooi(
      tester,
      route: '/checklists',
      overrides: [
        checklistApiProvider.overrideWithValue(api),
        authUserProvider.overrideWith((ref) => Stream.value(user)),
      ],
    );
    expect(find.text('Vypin'), findsOneWidget);
    await tester.tap(find.byKey(const Key('session-s1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('checklist')), findsOneWidget);
    await tester.tap(find.byKey(const Key('deleteChecklist')));
    await tester.pumpAndSettle();
    expect(api.sessions, isEmpty);
  });
}
