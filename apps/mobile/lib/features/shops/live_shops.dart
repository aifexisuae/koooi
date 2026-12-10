import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/palette.dart';
import '../../data/data_providers.dart';
import '../../data/shops_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/brand.dart';
import '../../ui/labels.dart';
import '../../ui/widgets.dart';
import '../common/app_bar_actions.dart';
import 'live_products.dart';

/// Live shops and offers (FR-10/11) once the shops.offers flag is on.
/// Anyone can browse; claiming needs sign-in. Codes are shown once, as a
/// QR code that opens the shop's redeem form, plus the typed code.
class LiveShopsScreen extends ConsumerStatefulWidget {
  const LiveShopsScreen({super.key});

  @override
  ConsumerState<LiveShopsScreen> createState() => _LiveShopsScreenState();
}

class _LiveShopsScreenState extends ConsumerState<LiveShopsScreen> {
  List<LiveOffer>? _offers;
  List<LiveShop>? _shops;
  List<MyClaim>? _claims;
  bool _failed = false;
  final _ordersKey = GlobalKey<MyOrdersTabState>();

  ShopsApi get _api => ref.read(shopsApiProvider)!;
  String get _locale => Localizations.localeOf(context).languageCode;
  bool get _signedIn => ref.read(signedInUidProvider) != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_offers == null && !_failed) _load();
  }

  Future<void> _load() async {
    try {
      final offers = await _api.offers(_locale);
      final shops = await _api.shops(_locale);
      final claims = _signedIn ? await _api.myClaims(_locale) : <MyClaim>[];
      if (!mounted) return;
      setState(() {
        _offers = offers;
        _shops = shops;
        _claims = claims;
        _failed = false;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _claim(LiveOffer o) async {
    final l = AppLocalizations.of(context);
    if (!_signedIn) {
      _say(l.claimSignIn);
      context.push('/account');
      return;
    }
    try {
      final code = await _api.claim(o.id);
      if (!mounted) return;
      await _showCode(o.title, o.shopName, code.code, code.expiresAt);
      _load();
    } on ClaimException catch (e) {
      _say(
        e.problem == ClaimProblem.already ? l.claimAlready : l.claimUnavailable,
      );
    } catch (_) {
      _say(l.errorGeneric);
    }
  }

  Future<void> _newCode(MyClaim c) async {
    final l = AppLocalizations.of(context);
    try {
      final code = await _api.newCode(c.id);
      if (!mounted) return;
      await _showCode(c.title, c.shopName, code, c.expiresAt);
      _load();
    } catch (_) {
      _say(l.claimUnavailable);
    }
  }

  Future<void> _cancel(MyClaim c) async {
    try {
      await _api.cancel(c.id);
      _load();
    } catch (_) {
      if (mounted) _say(AppLocalizations.of(context).errorGeneric);
    }
  }

  Future<void> _showCode(
    String title,
    String shop,
    String code,
    DateTime until,
  ) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ClaimCodeScreen(
        title: title,
        shopName: shop,
        code: code,
        expiresAt: until,
        redeemUrl: _redeemUrl(code),
      ),
    ),
  );

  /// The QR opens the shop's redeem form with the code filled in (staff
  /// still confirm). Without a website address the QR holds just the code.
  String _redeemUrl(String code) {
    final web = ref.read(webUrlProvider);
    return web.isEmpty ? code : '$web/$_locale/merchant/redeem?code=$code';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final signedIn = ref.watch(signedInUidProvider) != null;
    final orders = ref.watch(liveOrdersProvider);
    return DefaultTabController(
      length:
          2 +
          (signedIn ? 1 : 0) +
          (orders ? 1 : 0) +
          (orders && signedIn ? 1 : 0),
      child: Scaffold(
        appBar: AppBar(
          flexibleSpace: const HeroGradient(),
          title: Text(l.tabShops),
          actions: commonAppBarActions(context),
          bottom: TabBar(
            isScrollable: signedIn || orders,
            tabs: [
              Tab(text: l.shopsOffers),
              if (orders) Tab(text: l.ordersProducts),
              Tab(text: l.shopsList),
              if (signedIn) Tab(text: l.myOffersTitle),
              if (orders && signedIn) Tab(text: l.ordersMine),
            ],
          ),
        ),
        body: _failed
            ? Center(
                child: TextButton(
                  onPressed: _load,
                  child: Text(l.errorGeneric),
                ),
              )
            : _offers == null
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _offersTab(l),
                  if (orders)
                    ProductsTab(
                      onReserved: () => _ordersKey.currentState?.reload(),
                    ),
                  _shopsTab(l),
                  if (signedIn) _claimsTab(l),
                  if (orders && signedIn) MyOrdersTab(key: _ordersKey),
                ],
              ),
      ),
    );
  }

  Widget _list(List<Widget> children) => RefreshIndicator(
    onRefresh: _load,
    child: ListView(
      padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
      children: [
        for (final c in children)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              bottom: KoooiTokens.space3,
            ),
            child: c,
          ),
      ],
    ),
  );

  Widget _offersTab(AppLocalizations l) => _list([
    if (_offers!.isEmpty) EmptyState(title: l.liveNoOffers),
    for (final o in _offers!)
      LiveOfferCard(
        key: ValueKey('offer-${o.id}'),
        offer: o,
        onClaim: o.soldOut ? null : () => _claim(o),
      ),
  ]);

  Widget _shopsTab(AppLocalizations l) => _list([
    if (_shops!.isEmpty) EmptyState(title: l.liveNoShops),
    for (final s in _shops!)
      Card(
        child: ListTile(
          leading: Icon(
            Icons.storefront,
            color: context.palette.primary,
            size: 36,
          ),
          title: Text(s.name),
          subtitle: Text(
            [
              s.districtName,
              if (s.hours != null) l.shopHours(s.hours!),
            ].join(' · '),
          ),
          trailing: Icon(
            Icons.verified,
            color: KoooiTokens.success,
            semanticLabel: l.shopsVerified,
          ),
        ),
      ),
  ]);

  Widget _claimsTab(AppLocalizations l) {
    final fmt = Fmt(context);
    String state(String s) => switch (s) {
      'redeemed' => l.claimStateRedeemed,
      'expired' => l.claimStateExpired,
      'cancelled' => l.claimStateCancelled,
      _ => l.claimStateClaimed,
    };
    return _list([
      if (_claims!.isEmpty) EmptyState(title: l.myOffersEmpty),
      for (final c in _claims!)
        Card(
          key: ValueKey('claim-${c.id}'),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.title, style: Theme.of(context).textTheme.titleMedium),
                Text(c.shopName),
                const SizedBox(height: KoooiTokens.space1),
                Text(
                  '${state(c.state)} · ${l.claimUseBy(fmt.date(c.expiresAt))} · ${l.claimCodeEnds(c.codeHint)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (c.state == 'claimed') ...[
                  const SizedBox(height: KoooiTokens.space2),
                  Wrap(
                    spacing: KoooiTokens.space2,
                    children: [
                      FilledButton.icon(
                        key: ValueKey('newCode-${c.id}'),
                        onPressed: () => _newCode(c),
                        icon: const Icon(Icons.qr_code_2),
                        label: Text(l.claimNewCode),
                      ),
                      OutlinedButton(
                        onPressed: () => _cancel(c),
                        child: Text(l.claimCancel),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
    ]);
  }
}

class LiveOfferCard extends StatelessWidget {
  const LiveOfferCard({super.key, required this.offer, required this.onClaim});
  final LiveOffer offer;
  final VoidCallback? onClaim;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final o = offer;
    final theme = Theme.of(context).textTheme;
    final translated =
        o.textLocale == Localizations.localeOf(context).languageCode;
    String money(double v) =>
        fmt.number(v, decimals: v == v.roundToDouble() ? 0 : 2);
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: KoooiTokens.space2,
              children: [
                if (o.sponsored) Chip(label: Text(l.offerSponsored)),
                if (o.soldOut) Chip(label: Text(l.offerSoldOut)),
              ],
            ),
            Text(o.title, style: theme.titleMedium),
            Text('${o.shopName} · ${o.districtName}'),
            if (o.price != null)
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: l.offerPrice(money(o.price!)),
                      style: theme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (o.originalPrice != null && o.originalPrice! > o.price!)
                      TextSpan(
                        text: '  ${l.offerWasPrice(money(o.originalPrice!))}',
                        style: theme.bodySmall?.copyWith(
                          decoration: TextDecoration.lineThrough,
                          color: KoooiTokens.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
            if (o.details != null) Text(o.details!),
            if (o.terms != null) ...[
              SectionTitle(l.offerTerms),
              Text(o.terms!, style: theme.bodySmall),
            ],
            const SizedBox(height: KoooiTokens.space1),
            Text(
              l.offerValidUntil(fmt.date(o.endsAt)),
              style: theme.bodySmall?.copyWith(color: KoooiTokens.textMuted),
            ),
            if (!translated)
              Text(
                l.offerTranslationMissing,
                style: theme.bodySmall?.copyWith(color: KoooiTokens.textMuted),
              ),
            const SizedBox(height: KoooiTokens.space2),
            FilledButton.icon(
              key: ValueKey('claim-${o.id}'),
              onPressed: onClaim,
              icon: const Icon(Icons.local_offer_outlined),
              label: Text(l.offerClaim),
            ),
          ],
        ),
      ),
    );
  }
}

/// The code, shown once: a QR for the shop's phone camera and the typed code.
class ClaimCodeScreen extends StatelessWidget {
  const ClaimCodeScreen({
    super.key,
    required this.title,
    required this.shopName,
    required this.code,
    required this.expiresAt,
    required this.redeemUrl,
  });
  final String title;
  final String shopName;
  final String code;
  final DateTime expiresAt;
  final String redeemUrl;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt(context);
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const HeroGradient(),
        title: Text(shopName),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          Text(title, style: theme.headlineSmall),
          const SizedBox(height: KoooiTokens.space4),
          Card(
            color: KoooiTokens.colorWhite,
            child: Padding(
              padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
              child: Column(
                children: [
                  QrImageView(
                    key: const ValueKey('claimQr'),
                    data: redeemUrl,
                    size: 220,
                    backgroundColor: KoooiTokens.colorWhite,
                    semanticsLabel: l.offerShowAtCounter,
                  ),
                  const SizedBox(height: KoooiTokens.space3),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: SelectableText(
                      '${code.substring(0, 4)} ${code.substring(4)}',
                      key: const ValueKey('claimCode'),
                      style: theme.headlineMedium?.copyWith(
                        letterSpacing: 4,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: KoooiTokens.space2),
                  Text(l.offerShowAtCounter, textAlign: TextAlign.center),
                  Text(
                    l.claimUseBy(fmt.date(expiresAt)),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: KoooiTokens.space2),
                  Text(
                    l.claimCodeOnce,
                    textAlign: TextAlign.center,
                    style: theme.bodySmall?.copyWith(
                      color: KoooiTokens.textMuted,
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
