import '../../app/palette.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/data_providers.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../prototype/models.dart';
import '../../prototype/sample_data.dart';
import '../../ui/labels.dart';
import '../../ui/widgets.dart';
import '../common/app_bar_actions.dart';
import '../../ui/brand.dart';
import 'live_shops.dart';

/// Shops (FR-10): verified shop profiles and offers. Commerce stays off.
/// Live data once the shops.offers flag is on; samples until then.
class ShopsScreen extends ConsumerWidget {
  const ShopsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(liveShopsProvider)
      ? const LiveShopsScreen()
      : const _SampleShops();
}

class _SampleShops extends ConsumerWidget {
  const _SampleShops();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final now = ref.watch(nowProvider);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          flexibleSpace: const HeroGradient(),
          title: Text(l.tabShops),
          actions: commonAppBarActions(context),
          bottom: TabBar(
            tabs: [
              Tab(text: l.shopsOffers),
              Tab(text: l.shopsList),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
              children: [
                for (final o in SampleData.offers)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      bottom: KoooiTokens.space3,
                    ),
                    child: OfferCard(offer: o, now: now),
                  ),
              ],
            ),
            ListView(
              padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
              children: [
                for (final s in SampleData.shops)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      bottom: KoooiTokens.space3,
                    ),
                    child: Card(
                      child: ListTile(
                        leading: Icon(
                          Icons.storefront,
                          color: context.palette.primary,
                          size: 36,
                        ),
                        title: Text(s.name.of(locale)),
                        subtitle: Text(
                          '${s.district.of(locale)} · ${l.shopHours(s.hours)}',
                        ),
                        trailing: _VerifiedTag(verified: s.verified),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _VerifiedTag extends StatelessWidget {
  const _VerifiedTag({required this.verified});
  final bool verified;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Tooltip(
      message: verified ? l.shopsVerified : l.shopsPending,
      child: Icon(
        verified ? Icons.verified : Icons.hourglass_empty,
        color: verified ? KoooiTokens.success : KoooiTokens.textMuted,
        semanticLabel: verified ? l.shopsVerified : l.shopsPending,
      ),
    );
  }
}

class OfferCard extends StatelessWidget {
  const OfferCard({super.key, required this.offer, required this.now});
  final Offer offer;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final fmt = Fmt(context);
    final shop = SampleData.shopById(offer.shopId);
    final expired = offer.validUntil.isBefore(now);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(KoooiTokens.radiusXl),
        onTap: () => context.push('/offers/${offer.id}'),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ToneTile(
                Icons.local_offer_outlined,
                expired ? TileTone.slate : TileTone.sun,
                size: 44,
              ),
              const SizedBox(width: KoooiTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: KoooiTokens.space2,
                      runSpacing: KoooiTokens.space1,
                      children: [
                        if (offer.sponsored) _Tag(text: l.offerSponsored),
                        if (expired)
                          _Tag(
                            text: l.offerExpired,
                            colour: KoooiTokens.danger,
                          ),
                        const SampleBadge(),
                      ],
                    ),
                    const SizedBox(height: KoooiTokens.space2),
                    Text(
                      offer.title.of(locale),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(shop.name.of(locale)),
                    const SizedBox(height: KoooiTokens.space1),
                    Text(
                      l.offerValidUntil(fmt.date(offer.validUntil)),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, this.colour});
  final String text;
  final Color? colour;

  @override
  Widget build(BuildContext context) {
    final c = colour ?? context.palette.secondary;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: KoooiTokens.space2,
        vertical: KoooiTokens.space1 / 2,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: c),
        borderRadius: BorderRadius.circular(KoooiTokens.radiusPill),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: c),
      ),
    );
  }
}

/// Offer details with claim code (FR-10/FR-11). Real codes are single-use
/// and redeemed server-side; this shows a sample code only.
class OfferScreen extends ConsumerStatefulWidget {
  const OfferScreen({super.key, required this.offerId});
  final String offerId;

  @override
  ConsumerState<OfferScreen> createState() => _OfferScreenState();
}

class _OfferScreenState extends ConsumerState<OfferScreen> {
  bool _claimed = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final fmt = Fmt(context);
    final offer = SampleData.offers
        .where((o) => o.id == widget.offerId)
        .firstOrNull;
    if (offer == null) {
      return Scaffold(
        appBar: AppBar(flexibleSpace: const HeroGradient()),
        body: Center(child: Text(l.offerNotFound)),
      );
    }
    final shop = SampleData.shopById(offer.shopId);
    final expired = offer.validUntil.isBefore(ref.watch(nowProvider));
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const HeroGradient(),
        title: Text(shop.name.of(locale)),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          Text(
            offer.title.of(locale),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: KoooiTokens.space1),
          Row(
            children: [
              _VerifiedTag(verified: shop.verified),
              const SizedBox(width: KoooiTokens.space1),
              Expanded(
                child: Text(
                  '${shop.name.of(locale)} · ${shop.district.of(locale)}',
                ),
              ),
            ],
          ),
          const SizedBox(height: KoooiTokens.space1),
          Text(
            expired
                ? l.offerExpired
                : l.offerValidUntil(fmt.date(offer.validUntil)),
            style: TextStyle(
              color: expired ? KoooiTokens.danger : KoooiTokens.textMuted,
            ),
          ),
          SectionTitle(l.offerTerms),
          Text(offer.terms.of(locale)),
          const SizedBox(height: KoooiTokens.space6),
          if (_claimed)
            _ClaimCode(code: offer.code)
          else
            FilledButton.icon(
              onPressed: expired ? null : () => setState(() => _claimed = true),
              icon: const Icon(Icons.qr_code_2),
              label: Text(l.offerClaim),
            ),
        ],
      ),
    );
  }
}

class _ClaimCode extends StatelessWidget {
  const _ClaimCode({required this.code});
  final String code;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Card(
      color: KoooiTokens.colorWhite,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        child: Column(
          children: [
            SizedBox(
              width: 160,
              height: 160,
              child: CustomPaint(painter: _SampleCodePainter(code)),
            ),
            const SizedBox(height: KoooiTokens.space3),
            SelectableText(
              code,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(letterSpacing: 2, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: KoooiTokens.space2),
            Text(l.offerShowAtCounter, textAlign: TextAlign.center),
            const SizedBox(height: KoooiTokens.space1),
            Text(
              l.offerSampleCode,
              textAlign: TextAlign.center,
              style: const TextStyle(color: KoooiTokens.danger),
            ),
          ],
        ),
      ),
    );
  }
}

/// A QR-like pattern derived from the code. Not a scannable QR code: the
/// prototype has no QR dependency and nothing to redeem.
class _SampleCodePainter extends CustomPainter {
  const _SampleCodePainter(this.code);
  final String code;

  @override
  void paint(Canvas canvas, Size size) {
    const n = 21;
    final cell = size.width / n;
    final paint = Paint()..color = KoooiTokens.colorNeutral900;
    var seed = code.codeUnits.fold<int>(7, (a, b) => (a * 31 + b) & 0x7fffffff);
    bool finder(int x, int y) {
      for (final (ox, oy) in const [(0, 0), (n - 7, 0), (0, n - 7)]) {
        final dx = x - ox, dy = y - oy;
        if (dx >= 0 && dx < 7 && dy >= 0 && dy < 7) {
          final edge = dx == 0 || dy == 0 || dx == 6 || dy == 6;
          final core = dx >= 2 && dx <= 4 && dy >= 2 && dy <= 4;
          return edge || core;
        }
      }
      return false;
    }

    bool inFinder(int x, int y) =>
        (x < 8 && y < 8) || (x >= n - 8 && y < 8) || (x < 8 && y >= n - 8);

    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        seed = (seed * 1103515245 + 12345) & 0x7fffffff;
        final on = inFinder(x, y) ? finder(x, y) : seed % 3 == 0;
        if (on) {
          canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SampleCodePainter old) => old.code != code;
}
