import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:koooi/data/orders_api.dart';
import 'package:material_ui/material_ui.dart';

import 'live_shops_test.dart' show FakeShopsApi;
import 'test_app.dart';

class FakeOrdersApi implements OrdersApi {
  final reserved = <({String optionId, int qty, String clientKey})>[];
  final cancelled = <String>[];
  var soldOut = false;

  @override
  Future<List<ShopProduct>> products(String locale) async => const [
    ShopProduct(
      id: 'p1',
      shopId: 's1',
      shopName: 'Kochi Tackle House',
      name: 'Braided line',
      textLocale: 'en',
      options: [
        ProductOption(
          id: 'v1',
          label: '100 m',
          priceMinor: 45000,
          currency: 'INR',
          inStock: true,
        ),
        ProductOption(
          id: 'v2',
          label: '300 m',
          priceMinor: 99000,
          currency: 'INR',
          inStock: false,
        ),
      ],
    ),
  ];

  @override
  Future<PlacedOrder> reserve({
    required String shopId,
    required String optionId,
    required int qty,
    required String clientKey,
  }) async {
    if (soldOut) throw const OrderException(OrderProblem.outOfStock);
    reserved.add((optionId: optionId, qty: qty, clientKey: clientKey));
    return (id: 'o1', ref: 'K-1234', collectBy: DateTime.utc(2026, 12, 12));
  }

  @override
  Future<List<MyOrder>> myOrders() async => [
    if (reserved.isNotEmpty && cancelled.isEmpty)
      MyOrder(
        id: 'o1',
        ref: 'K-1234',
        state: 'placed',
        shopName: 'Kochi Tackle House',
        totalMinor: 90000,
        currency: 'INR',
        collectBy: DateTime.utc(2026, 12, 12),
        lines: const [
          OrderLine(
            productName: 'Braided line',
            optionLabel: '100 m',
            qty: 2,
            lineMinor: 90000,
          ),
        ],
      ),
  ];

  @override
  Future<void> cancel(String orderId) async => cancelled.add(orderId);
}

void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  Future<FakeOrdersApi> open(
    WidgetTester tester, {
    String? uid,
    bool orders = true,
  }) async {
    final api = FakeOrdersApi();
    await pumpKoooi(
      tester,
      overrides: [
        shopsApiProvider.overrideWithValue(FakeShopsApi()),
        ordersApiProvider.overrideWithValue(api),
        liveShopsProvider.overrideWithValue(true),
        liveOrdersProvider.overrideWithValue(orders),
        signedInUidProvider.overrideWithValue(uid),
      ],
    );
    await tester.tap(find.byIcon(Icons.storefront_outlined));
    await settle(tester);
    return api;
  }

  testWidgets('products stay hidden while commerce is off', (tester) async {
    await open(tester, uid: 'u1', orders: false);
    expect(find.text('Products'), findsNothing);
  });

  testWidgets('angler reserves two, sees pay-at-shop, then cancels', (
    tester,
  ) async {
    final api = await open(tester, uid: 'u1');
    await tester.tap(find.text('Products'));
    await settle(tester);
    expect(find.text('Braided line'), findsOneWidget);
    expect(find.byKey(const Key('reserve-v2')), findsNothing);
    await tester.tap(find.byKey(const Key('reserve-v1')));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.add));
    await settle(tester);
    expect(find.text('2'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirmReserve')));
    await settle(tester);
    expect(api.reserved.single.qty, 2);
    expect(api.reserved.single.clientKey, isNotEmpty);

    await tester.ensureVisible(find.text('My orders'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My orders'));
    await settle(tester);
    expect(find.byKey(const Key('order-o1')), findsOneWidget);
    await tester.tap(find.byKey(const Key('cancelOrder-o1')));
    await settle(tester);
    expect(api.cancelled, ['o1']);
    expect(find.byKey(const Key('order-o1')), findsNothing);
  });

  testWidgets('guests are asked to sign in before reserving', (tester) async {
    final api = await open(tester);
    expect(find.text('My orders'), findsNothing);
    await tester.tap(find.text('Products'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('reserve-v1')));
    await settle(tester);
    expect(api.reserved, isEmpty);
  });

  testWidgets('sold out at the last moment says so', (tester) async {
    final api = await open(tester, uid: 'u1')
      ..soldOut = true;
    await tester.tap(find.text('Products'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('reserve-v1')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('confirmReserve')));
    await settle(tester);
    expect(api.reserved, isEmpty);
  });
}
