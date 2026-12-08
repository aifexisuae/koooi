import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/shops_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'test_app.dart';

class FakeShopsApi implements ShopsApi {
  final claimed = <String>[];
  final cancelled = <String>[];
  var already = false;

  @override
  Future<List<LiveOffer>> offers(String locale) async => [
    LiveOffer(
      id: 'o1',
      shopSlug: 'kochi-tackle',
      shopName: 'Kochi Tackle House',
      districtName: 'Ernakulam',
      title: '10% off lures',
      textLocale: 'en',
      terms: 'One per customer',
      price: 450,
      originalPrice: 500,
      endsAt: DateTime.utc(2026, 12, 30),
      fulfilment: 'pickup',
      sponsored: true,
      soldOut: false,
    ),
  ];

  @override
  Future<List<LiveShop>> shops(String locale) async => const [
    LiveShop(
      slug: 'kochi-tackle',
      name: 'Kochi Tackle House',
      districtName: 'Ernakulam',
      liveOffers: 1,
    ),
  ];

  @override
  Future<ClaimCode> claim(String offerId) async {
    if (already) throw const ClaimException(ClaimProblem.already);
    claimed.add(offerId);
    return (
      claimId: 'c1',
      code: 'ABCD2345',
      expiresAt: DateTime.utc(2026, 12, 15),
    );
  }

  @override
  Future<List<MyClaim>> myClaims(String locale) async => [
    if (claimed.isNotEmpty)
      MyClaim(
        id: 'c1',
        shopName: 'Kochi Tackle House',
        title: '10% off lures',
        state: 'claimed',
        codeHint: '45',
        expiresAt: DateTime.utc(2026, 12, 15),
      ),
  ];

  @override
  Future<String> newCode(String claimId) async => 'WXYZ6789';

  @override
  Future<void> cancel(String claimId) async => cancelled.add(claimId);
}

void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  Future<FakeShopsApi> open(WidgetTester tester, {String? uid}) async {
    final api = FakeShopsApi();
    await pumpKoooi(
      tester,
      overrides: [
        shopsApiProvider.overrideWithValue(api),
        liveShopsProvider.overrideWithValue(true),
        signedInUidProvider.overrideWithValue(uid),
        webUrlProvider.overrideWithValue('https://koooi.test'),
      ],
    );
    await tester.tap(find.byIcon(Icons.storefront_outlined));
    await settle(tester);
    return api;
  }

  testWidgets('signed-in angler claims an offer and sees a QR code once', (
    tester,
  ) async {
    final api = await open(tester, uid: 'u1');
    expect(find.text('10% off lures'), findsOneWidget);
    expect(find.text('Sponsored'), findsOneWidget);
    await tester.tap(find.byKey(const Key('claim-o1')));
    await settle(tester);
    expect(api.claimed, ['o1']);
    expect(find.byKey(const Key('claimQr')), findsOneWidget);
    expect(find.text('ABCD 2345'), findsOneWidget);
    final qr = tester.widget<QrImageView>(find.byKey(const Key('claimQr')));
    expect(qr, isNotNull);

    await tester.pageBack();
    await settle(tester);
    await tester.tap(find.text('My offers'));
    await settle(tester);
    expect(find.byKey(const Key('claim-c1')), findsOneWidget);
    await tester.tap(find.byKey(const Key('newCode-c1')));
    await settle(tester);
    expect(find.text('WXYZ 6789'), findsOneWidget);
  });

  testWidgets('guests are asked to sign in before claiming', (tester) async {
    final api = await open(tester);
    await tester.tap(find.byKey(const Key('claim-o1')));
    await settle(tester);
    expect(api.claimed, isEmpty);
  });

  testWidgets('a second claim says it is already claimed', (tester) async {
    final api = await open(tester, uid: 'u1')
      ..already = true;
    await tester.tap(find.byKey(const Key('claim-o1')));
    await settle(tester);
    expect(api.claimed, isEmpty);
    expect(find.textContaining('already claimed'), findsOneWidget);
  });
}
