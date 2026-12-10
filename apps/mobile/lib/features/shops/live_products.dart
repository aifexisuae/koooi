import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../data/catch_sync.dart' show newClientUuid;
import '../../data/data_providers.dart';
import '../../data/orders_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/brand.dart';
import '../../ui/labels.dart';

/// Paise as rupees in the reader's language (Latin digits, like Fmt).
String formatMinor(BuildContext context, int minor, String currency) {
  final f = NumberFormat.simpleCurrency(
    locale: Localizations.localeOf(context).toLanguageTag(),
    name: currency,
  );
  return f.format(minor / 100);
}

/// Products to reserve (S10). Anglers reserve online and pay the shop when
/// they collect; the app takes no payment. Stock and prices come from the
/// server, which holds the stock until pickup.
class ProductsTab extends ConsumerStatefulWidget {
  const ProductsTab({super.key, required this.onReserved});

  /// Called after a reservation so the orders tab can refresh.
  final VoidCallback onReserved;

  @override
  ConsumerState<ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends ConsumerState<ProductsTab> {
  List<ShopProduct>? _products;
  bool _failed = false;

  OrdersApi get _api => ref.read(ordersApiProvider)!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_products == null && !_failed) _load();
  }

  Future<void> _load() async {
    try {
      final list = await _api.products(
        Localizations.localeOf(context).languageCode,
      );
      if (mounted) {
        setState(() {
          _products = list;
          _failed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _reserve(ShopProduct p, ProductOption o) async {
    final l = AppLocalizations.of(context);
    if (ref.read(signedInUidProvider) == null) {
      _say(l.ordersSignIn);
      context.push('/account');
      return;
    }
    final qty = await showDialog<int>(
      context: context,
      builder: (_) => _ConfirmDialog(product: p, option: o),
    );
    if (qty == null || !mounted) return;
    try {
      final placed = await _api.reserve(
        shopId: p.shopId,
        optionId: o.id,
        qty: qty,
        clientKey: newClientUuid(),
      );
      if (!mounted) return;
      _say(l.ordersPlaced(placed.ref));
      widget.onReserved();
      _load();
    } on OrderException catch (e) {
      _say(
        e.problem == OrderProblem.outOfStock
            ? l.ordersSoldOutNow
            : l.errorGeneric,
      );
      _load();
    } catch (_) {
      _say(l.errorGeneric);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (_failed) {
      return Center(
        child: TextButton(onPressed: _load, child: Text(l.errorGeneric)),
      );
    }
    final products = _products;
    if (products == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final theme = Theme.of(context).textTheme;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          Text(l.ordersPayAtShop, style: theme.bodyMedium),
          const SizedBox(height: KoooiTokens.space3),
          if (products.isEmpty) EmptyState(title: l.ordersNoProducts),
          for (final p in products)
            Card(
              key: ValueKey('product-${p.id}'),
              child: Padding(
                padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: theme.titleMedium),
                    Text(p.shopName),
                    if (p.description != null) Text(p.description!),
                    const SizedBox(height: KoooiTokens.space2),
                    for (final o in p.options)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          bottom: KoooiTokens.space2,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${o.label} · ${formatMinor(context, o.priceMinor, o.currency)}',
                                style: theme.titleSmall,
                              ),
                            ),
                            o.inStock
                                ? FilledButton(
                                    key: ValueKey('reserve-${o.id}'),
                                    onPressed: () => _reserve(p, o),
                                    child: Text(l.ordersReserve),
                                  )
                                : Text(
                                    l.ordersOutOfStock,
                                    style: theme.bodySmall?.copyWith(
                                      color: KoooiTokens.textMuted,
                                    ),
                                  ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Quantity and total, with a clear "pay at the shop" note.
class _ConfirmDialog extends StatefulWidget {
  const _ConfirmDialog({required this.product, required this.option});
  final ShopProduct product;
  final ProductOption option;

  @override
  State<_ConfirmDialog> createState() => _ConfirmDialogState();
}

class _ConfirmDialogState extends State<_ConfirmDialog> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final o = widget.option;
    return AlertDialog(
      title: Text(l.ordersConfirmTitle(widget.product.shopName)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${widget.product.name} · ${o.label}'),
          const SizedBox(height: KoooiTokens.space2),
          Row(
            children: [
              Expanded(child: Text(l.ordersQuantity)),
              IconButton(
                onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                icon: const Icon(Icons.remove),
              ),
              Text('$_qty', key: const ValueKey('orderQty')),
              IconButton(
                onPressed: _qty < 20 ? () => setState(() => _qty++) : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          Text(
            l.ordersConfirmTotal(
              formatMinor(context, o.priceMinor * _qty, o.currency),
            ),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: KoooiTokens.space2),
          Text(l.ordersPayAtShop, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.ordersBack),
        ),
        FilledButton(
          key: const ValueKey('confirmReserve'),
          onPressed: () => Navigator.of(context).pop(_qty),
          child: Text(l.ordersConfirm),
        ),
      ],
    );
  }
}

/// My reservations, newest first; cancel until the shop has them ready.
class MyOrdersTab extends ConsumerStatefulWidget {
  const MyOrdersTab({super.key});

  @override
  ConsumerState<MyOrdersTab> createState() => MyOrdersTabState();
}

class MyOrdersTabState extends ConsumerState<MyOrdersTab> {
  List<MyOrder>? _orders;
  bool _failed = false;

  OrdersApi get _api => ref.read(ordersApiProvider)!;

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    try {
      final list = await _api.myOrders();
      if (mounted) {
        setState(() {
          _orders = list;
          _failed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _cancel(MyOrder o) async {
    try {
      await _api.cancel(o.id);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).errorGeneric)),
        );
      }
    }
    reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (_failed) {
      return Center(
        child: TextButton(onPressed: reload, child: Text(l.errorGeneric)),
      );
    }
    final orders = _orders;
    if (orders == null) return const Center(child: CircularProgressIndicator());
    final fmt = Fmt(context);
    final theme = Theme.of(context).textTheme;
    String state(String s) => switch (s) {
      'accepted' => l.ordersStateAccepted,
      'ready' => l.ordersStateReady,
      'collected' => l.ordersStateCollected,
      'declined' => l.ordersStateDeclined,
      'cancelled' => l.ordersStateCancelled,
      'expired' => l.ordersStateExpired,
      _ => l.ordersStatePlaced,
    };
    return RefreshIndicator(
      onRefresh: reload,
      child: ListView(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          if (orders.isEmpty) EmptyState(title: l.ordersEmpty),
          for (final o in orders)
            Card(
              key: ValueKey('order-${o.id}'),
              child: Padding(
                padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(o.ref, style: theme.titleMedium),
                    ),
                    Text(o.shopName),
                    if (o.shopAddress != null)
                      Text(o.shopAddress!, style: theme.bodySmall),
                    const SizedBox(height: KoooiTokens.space1),
                    for (final line in o.lines)
                      Text(
                        '${line.qty} × ${line.productName} (${line.optionLabel})',
                      ),
                    Text(
                      formatMinor(context, o.totalMinor, o.currency),
                      style: theme.titleSmall,
                    ),
                    const SizedBox(height: KoooiTokens.space1),
                    Text(
                      [
                        state(o.state),
                        if (o.state == 'placed' ||
                            o.state == 'accepted' ||
                            o.state == 'ready')
                          l.ordersCollectBy(fmt.date(o.collectBy)),
                      ].join(' · '),
                      style: theme.bodySmall,
                    ),
                    if (o.cancellable) ...[
                      const SizedBox(height: KoooiTokens.space2),
                      OutlinedButton(
                        key: ValueKey('cancelOrder-${o.id}'),
                        onPressed: () => _cancel(o),
                        child: Text(l.ordersCancel),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
