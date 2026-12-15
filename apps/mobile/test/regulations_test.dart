import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/data/regulations_api.dart';
import 'package:koooi/features/account/account_providers.dart';
import 'package:koooi/features/account/auth_repository.dart';
import 'package:koooi/features/regulations/regulations_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

/// S14-03 fishing regulations against a fake of list_regulations.
class FakeRegulationsApi implements RegulationsApi {
  FakeRegulationsApi(this.rows);
  final List<Map<String, dynamic>> rows;
  final acked = <String>[];
  final asked = <(String, String?)>[];

  @override
  Future<List<Regulation>> list(String locale, {String? regionCode}) async {
    asked.add((locale, regionCode));
    return [
      for (final r in rows)
        Regulation.fromJson({...r, 'acknowledged': acked.contains(r['id'])}),
    ];
  }

  @override
  Future<void> acknowledge(String id) async => acked.add(id);
}

final rules = <Map<String, dynamic>>[
  {
    'id': 'r1',
    'region_code': 'IN-KL',
    'region_name': 'Kerala',
    'category': 'season',
    'title': 'Monsoon trawling ban',
    'body': 'Mechanised trawling is **banned**.\n\n_Placeholder: verify._',
    'effective_from': '2026-06-15',
    'effective_until': '2026-12-31',
    'indicative': true,
    'in_force': true,
    'is_new': true,
    'highlight': true,
  },
  {
    'id': 'r2',
    'region_code': 'IN-KL',
    'region_name': 'Kerala',
    'species_slug': 'pearl-spot',
    'species_name': 'Pearl spot',
    'category': 'size_limit',
    'title': 'Pearl spot: minimum 15 cm',
    'body': '- Release smaller fish',
    'effective_from': '2026-01-01',
    'indicative': false,
  },
];

void main() {
  const user = AuthUser(id: 'u1', email: 'a@example.test');

  test('markdown spans bold and italic', () {
    final s = MarkdownText.spans('a **b** _c_ d');
    expect(s, hasLength(5));
    expect((s[1] as TextSpan).style?.fontWeight, FontWeight.w700);
    expect((s[3] as TextSpan).style?.fontStyle, FontStyle.italic);
  });

  testWidgets('Today shows a banner for a season in force', (tester) async {
    await pumpKoooi(
      tester,
      overrides: [
        regulationsApiProvider.overrideWithValue(FakeRegulationsApi(rules)),
      ],
    );
    expect(find.byKey(const Key('regulationsBanner')), findsOneWidget);
    expect(find.text('Fishing rule in force now'), findsOneWidget);
    expect(find.text('Monsoon trawling ban'), findsOneWidget);
  });

  testWidgets('no banner once every rule is seen', (tester) async {
    await pumpKoooi(
      tester,
      overrides: [
        regulationsApiProvider.overrideWithValue(
          FakeRegulationsApi([
            {...rules.first, 'highlight': false},
          ]),
        ),
      ],
    );
    expect(find.byKey(const Key('regulationsBanner')), findsNothing);
  });

  testWidgets('browse, filter by category and acknowledge', (tester) async {
    final api = FakeRegulationsApi(rules);
    await pumpKoooi(
      tester,
      route: '/regulations',
      overrides: [
        regulationsApiProvider.overrideWithValue(api),
        authUserProvider.overrideWith((ref) => Stream.value(user)),
      ],
    );
    expect(find.byKey(const Key('regulation-r1')), findsOneWidget);
    expect(find.byKey(const Key('regulation-r2')), findsOneWidget);
    expect(find.byKey(const Key('species-r2')), findsOneWidget);
    expect(find.text('Placeholder: verify'), findsOneWidget);
    expect(find.text('In force now'), findsOneWidget);

    await tester.tap(find.byKey(const Key('regCat-size_limit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('regulation-r1')), findsNothing);
    expect(find.byKey(const Key('regulation-r2')), findsOneWidget);

    await tester.tap(find.byKey(const Key('regCat-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ack-r1')));
    await tester.pumpAndSettle();
    expect(api.acked, ['r1']);
    expect(find.byKey(const Key('seen-r1')), findsOneWidget);
  });

  testWidgets('guests browse without Got it, in Arabic', (tester) async {
    await pumpKoooi(
      tester,
      locale: 'ar',
      route: '/regulations',
      overrides: [
        regulationsApiProvider.overrideWithValue(FakeRegulationsApi(rules)),
      ],
    );
    expect(find.byKey(const Key('regulation-r1')), findsOneWidget);
    expect(find.byKey(const Key('ack-r1')), findsNothing);
    expect(find.text('قواعد الصيد'), findsOneWidget);
  });
}
