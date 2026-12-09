import 'package:supabase_flutter/supabase_flutter.dart';

/// One size or pack of a product, with its price in paise.
class ProductOption {
  const ProductOption({
    required this.id,
    required this.label,
    required this.priceMinor,
    required this.currency,
    required this.inStock,
  });

  factory ProductOption.fromJson(Map<String, dynamic> j) => ProductOption(
    id: j['id'] as String,
    label: j['label'] as String? ?? '',
    priceMinor: (j['price_minor'] as num).toInt(),
    currency: j['currency'] as String? ?? 'INR',
    inStock: j['in_stock'] as bool? ?? false,
  );

  final String id;
  final String label;
  final int priceMinor;
  final String currency;
  final bool inStock;
}

/// A product a verified shop sells for pickup, in the reader's language.
class ShopProduct {
  const ShopProduct({
    required this.id,
    required this.shopId,
    required this.shopName,
    required this.name,
    required this.textLocale,
    required this.options,
    this.description,
  });

  factory ShopProduct.fromJson(Map<String, dynamic> j) => ShopProduct(
    id: j['id'] as String,
    shopId: j['shop_id'] as String,
    shopName: j['shop_name'] as String? ?? '',
    name: j['name'] as String? ?? '',
    description: j['description'] as String?,
    textLocale: j['text_locale'] as String? ?? 'en',
    options: ((j['variants'] as List?) ?? const [])
        .cast<Map<String, dynamic>>()
        .map(ProductOption.fromJson)
        .toList(),
  );

  final String id;
  final String shopId;
  final String shopName;
  final String name;
  final String? description;
  final String textLocale;
  final List<ProductOption> options;
}

class OrderLine {
  const OrderLine({
    required this.productName,
    required this.optionLabel,
    required this.qty,
    required this.lineMinor,
  });

  final String productName;
  final String optionLabel;
  final int qty;
  final int lineMinor;
}

/// One of my reservations. I pay the shop when I collect.
class MyOrder {
  const MyOrder({
    required this.id,
    required this.ref,
    required this.state,
    required this.shopName,
    required this.totalMinor,
    required this.currency,
    required this.collectBy,
    required this.lines,
    this.shopAddress,
  });

  factory MyOrder.fromJson(Map<String, dynamic> j) {
    final shop = (j['shop'] as Map?)?.cast<String, dynamic>() ?? const {};
    return MyOrder(
      id: j['id'] as String,
      ref: j['ref'] as String? ?? '',
      state: j['state'] as String? ?? 'placed',
      shopName: shop['name'] as String? ?? '',
      shopAddress: shop['address'] as String?,
      totalMinor: (j['total_minor'] as num).toInt(),
      currency: j['currency'] as String? ?? 'INR',
      collectBy: DateTime.parse(j['expires_at'] as String),
      lines: ((j['items'] as List?) ?? const [])
          .cast<Map<String, dynamic>>()
          .map(
            (i) => OrderLine(
              productName: i['product_name'] as String? ?? '',
              optionLabel: i['variant_label'] as String? ?? '',
              qty: (i['qty'] as num).toInt(),
              lineMinor: (i['line_minor'] as num).toInt(),
            ),
          )
          .toList(),
    );
  }

  final String id;
  final String ref;

  /// placed, accepted, ready, collected, declined, cancelled or expired.
  final String state;
  final String shopName;
  final String? shopAddress;
  final int totalMinor;
  final String currency;
  final DateTime collectBy;
  final List<OrderLine> lines;

  bool get cancellable => state == 'placed' || state == 'accepted';
}

/// A reservation that just went through.
typedef PlacedOrder = ({String id, String ref, DateTime collectBy});

enum OrderProblem { outOfStock, unavailable }

class OrderException implements Exception {
  const OrderException(this.problem);
  final OrderProblem problem;
}

/// Reserve online, pay at the shop (S10). No payments go through the app;
/// prices, stock holds and every rule are enforced on the server.
abstract class OrdersApi {
  Future<List<ShopProduct>> products(String locale);
  Future<PlacedOrder> reserve({
    required String shopId,
    required String optionId,
    required int qty,
    required String clientKey,
  });
  Future<List<MyOrder>> myOrders();
  Future<void> cancel(String orderId);
}

class SupabaseOrdersApi implements OrdersApi {
  SupabaseOrdersApi(this._client);
  final SupabaseClient _client;

  List<Map<String, dynamic>> _rows(dynamic data) =>
      (data as List).cast<Map<String, dynamic>>();

  @override
  Future<List<ShopProduct>> products(String locale) async =>
      _rows(await _client.rpc('list_products', params: {'p_locale': locale}))
          .map(ShopProduct.fromJson)
          .toList();

  @override
  Future<PlacedOrder> reserve({
    required String shopId,
    required String optionId,
    required int qty,
    required String clientKey,
  }) async {
    try {
      final row = _rows(
        await _client.rpc(
          'place_order',
          params: {
            'p_shop': shopId,
            'p_items': [
              {'variant_id': optionId, 'qty': qty},
            ],
            'p_client_key': clientKey,
          },
        ),
      ).first;
      return (
        id: row['order_id'] as String,
        ref: row['ref'] as String,
        collectBy: DateTime.parse(row['expires_at'] as String),
      );
    } on PostgrestException catch (e) {
      throw OrderException(
        e.code == '23514' ? OrderProblem.outOfStock : OrderProblem.unavailable,
      );
    }
  }

  @override
  Future<List<MyOrder>> myOrders() async =>
      ((await _client.rpc('my_orders')) as List)
          .cast<Map<String, dynamic>>()
          .map(MyOrder.fromJson)
          .toList();

  @override
  Future<void> cancel(String orderId) =>
      _client.rpc('cancel_order', params: {'p_order': orderId});
}
