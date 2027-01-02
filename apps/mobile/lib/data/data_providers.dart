import '../core/env.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';
import '../design/tokens.g.dart';
import '../features/account/account_providers.dart';
import '../prototype/models.dart';
import '../prototype/sample_data.dart';
import 'catch_sync.dart';
import 'articles_api.dart';
import 'community_api.dart';
import 'notifications_api.dart';
import 'support_api.dart';
import 'events_api.dart';
import 'orders_api.dart';
import 'shops_api.dart';
import 'conditions_api.dart';
import 'device_location.dart';
import 'diary_api.dart';
import 'local_db.dart';

/// Overridden in main() when Supabase is configured; null keeps the app on
/// the phone only (guests, tests, builds without settings).
final diaryApiProvider = Provider<DiaryApi?>((ref) => null);

/// Public website base for the legal pages (WEB_URL at build time).
final webUrlProvider = Provider<String>((ref) => Env.webUrl);

/// Id of the signed-in angler, or null for guests.
final signedInUidProvider = Provider<String?>(
  (ref) => ref.watch(authUserProvider).value?.id,
);

/// True when the diary uses the angler's real data (signed in and a backend
/// is configured). Guests keep the sample data (Sprint 4 plan, S4-05).
final realDataProvider = Provider<bool>(
  (ref) =>
      ref.watch(signedInUidProvider) != null &&
      ref.watch(diaryApiProvider) != null,
);

enum SyncStatus { idle, syncing, synced, offline }

final syncControllerProvider = NotifierProvider<SyncController, SyncStatus>(
  SyncController.new,
);

/// Runs a sync when the angler signs in, after each save, and on demand.
class SyncController extends Notifier<SyncStatus> {
  @override
  SyncStatus build() {
    ref.listen(signedInUidProvider, (prev, next) {
      if (next != null && next != prev) scheduleMicrotask(sync);
    }, fireImmediately: true);
    return SyncStatus.idle;
  }

  bool _catalogueLoaded = false;

  Future<void> sync() async {
    final uid = ref.read(signedInUidProvider);
    final api = ref.read(diaryApiProvider);
    if (uid == null || api == null || state == SyncStatus.syncing) return;
    state = SyncStatus.syncing;
    final locale = ref.read(localeProvider).value?.languageCode ?? 'ml';
    final job = CatchSync(
      db: ref.read(localDbProvider),
      api: api,
      ownerId: uid,
      locale: locale,
    );
    var outcome = await job.run();
    if (outcome == SyncOutcome.synced && !_catalogueLoaded) {
      try {
        await job.refreshCatalogue([
          for (final l in supportedLocales) l.languageCode,
        ]);
        _catalogueLoaded = true;
      } on Exception {
        outcome = SyncOutcome.offline;
      }
    }
    if (!ref.mounted) return;
    state = outcome == SyncOutcome.synced
        ? SyncStatus.synced
        : SyncStatus.offline;
  }
}

final _catalogueRowsProvider = StreamProvider<List<CatalogueEntry>>(
  (ref) => ref.watch(localDbProvider).watchCatalogue(),
);

const _fallbackColours = [
  KoooiTokens.colorBlue500,
  KoooiTokens.colorAqua700,
  KoooiTokens.colorBlue700,
  KoooiTokens.colorCoral700,
];

Habitat _habitat(String h) => switch (h) {
  'freshwater' => Habitat.freshwater,
  'marine' => Habitat.marine,
  _ => Habitat.brackish,
};

/// Every species the app can name: the bundled sample set plus the server
/// catalogue cached on the phone (names in all four languages).
final speciesCatalogueProvider = Provider<Map<String, Species>>((ref) {
  final rows = ref.watch(_catalogueRowsProvider).value ?? const [];
  final bySlug = <String, Map<String, CatalogueEntry>>{};
  for (final r in rows) {
    (bySlug[r.slug] ??= {})[r.locale] = r;
  }
  final result = {for (final s in SampleData.species) s.id: s};
  var i = 0;
  for (final MapEntry(key: slug, value: byLocale) in bySlug.entries) {
    final en = byLocale['en'] ?? byLocale.values.first;
    final ml = byLocale['ml'];
    final sample = result[slug];
    result[slug] = Species(
      id: slug,
      common: LocalText(
        en.commonName,
        ml?.commonName ?? en.malayalamName ?? en.commonName,
        hi: byLocale['hi']?.commonName,
        ar: byLocale['ar']?.commonName,
      ),
      malayalam: ml?.commonName ?? en.malayalamName ?? en.commonName,
      scientific: en.scientificName,
      habitat: _habitat(en.habitat),
      colour: sample?.colour ?? _fallbackColours[i++ % _fallbackColours.length],
    );
  }
  return result;
});

/// Species in catalogue order, for pickers.
final speciesListProvider = Provider<List<Species>>((ref) {
  final rows = ref.watch(_catalogueRowsProvider).value ?? const [];
  final all = ref.watch(speciesCatalogueProvider);
  final ordered = <String>{
    for (final r in rows.where((r) => r.locale == 'en')) r.slug,
  };
  if (ordered.isEmpty) return SampleData.species;
  return [for (final slug in ordered) all[slug]!];
});

final mySpotsProvider = StreamProvider<List<MySpot>>((ref) {
  final uid = ref.watch(signedInUidProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(localDbProvider).watchSpots(uid);
});

/// Overridden in main() when Supabase is configured.
final conditionsApiProvider = Provider<ConditionsApi?>((ref) => null);

/// Flags switched on for this app; empty offline or without a backend, so
/// every flagged module stays off by default.
final enabledFlagsProvider = FutureProvider<Set<String>>((ref) async {
  final api = ref.watch(conditionsApiProvider);
  if (api == null) return const {};
  try {
    return await api.enabledFlags();
  } on Exception {
    return const {};
  }
});

bool flagOn(WidgetRef ref, String key) =>
    ref.watch(enabledFlagsProvider).value?.contains(key) ?? false;

/// Fallback places for the forecast, sky times and map when the phone's
/// position is unknown and the angler has no saved spot.
const kochiPoint = (lat: 9.93, lng: 76.26);
const dubaiPoint = (lat: 25.20, lng: 55.27);

/// The fallback picked from the phone's time zone: Gulf Standard Time
/// (UTC+4) gives Dubai, anything else Kochi (owner decision, 17 Dec 2026).
({double lat, double lng}) fallbackPointFor(Duration utcOffset) =>
    utcOffset == const Duration(hours: 4) ? dubaiPoint : kochiPoint;

/// [fallbackPointFor] the phone's current time zone.
final fallbackPointProvider = Provider<({double lat, double lng})>(
  (ref) => fallbackPointFor(ref.watch(phoneUtcOffsetProvider)),
);

/// Reads the phone's position (overridden in main.dart with GPS).
final deviceLocationProvider = Provider<DeviceLocation>(
  (ref) => const NoDeviceLocation(),
);

/// The phone's current position, or the reason it isn't available (never
/// an error, so it isn't retried behind the angler's back). Invalidate to
/// read it again (Today refreshes it on a timer and when the app comes back
/// to the foreground).
final devicePositionProvider = FutureProvider<DeviceFix>((ref) async {
  try {
    return DeviceFix.at(await ref.watch(deviceLocationProvider).current());
  } on LocationException catch (e) {
    return DeviceFix.none(e.problem);
  } on Exception {
    return const DeviceFix.none(LocationProblem.unavailable);
  }
});

/// The district the phone is in, in the app language; null when the
/// position or a backend is missing, or the phone is outside known districts.
final locatedDistrictProvider = FutureProvider<LocatedDistrict?>((ref) async {
  final at = (await ref.watch(devicePositionProvider.future)).position;
  if (at == null) return null;
  return (await ref.watch(districtAtProvider(at).future)).district;
});

/// The district at a position, looked up once for everything that needs it.
/// [known] is false when the lookup failed, which is not the same as being
/// outside every district.
final districtAtProvider = FutureProvider.autoDispose
    .family<({LocatedDistrict? district, bool known}), DevicePosition>((
      ref,
      at,
    ) async {
      final api = ref.watch(conditionsApiProvider);
      if (api == null) return (district: null, known: false);
      final locale = (await ref.watch(localeProvider.future)).languageCode;
      try {
        return (
          district: await api.locateDistrict(at.lat, at.lng, locale),
          known: true,
        );
      } on Exception {
        return (district: null, known: false);
      }
    });

/// The angler's saved spot nearest the phone, within 3 km, to preselect
/// when logging a catch; null without a position or a close spot.
final nearestSpotIdProvider = Provider<String?>((ref) {
  final here = ref.watch(devicePositionProvider).value?.position;
  final spots = ref.watch(mySpotsProvider).value ?? const [];
  if (here == null || spots.isEmpty) return null;
  String? best;
  var bestKm = 3.0;
  for (final s in spots) {
    final km = distanceKm(here.lat, here.lng, s.lat, s.lng);
    if (km <= bestKm) {
      bestKm = km;
      best = s.id;
    }
  }
  return best;
});

/// Great-circle distance in kilometres.
double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * r * math.asin(math.sqrt(a));
}

final liveConditionsProvider = FutureProvider<LiveConditions?>((ref) async {
  final api = ref.watch(conditionsApiProvider);
  final flags = await ref.watch(enabledFlagsProvider.future);
  if (api == null || !flags.contains('conditions.open_meteo')) return null;
  final here = (await ref.watch(devicePositionProvider.future)).position;
  // Without GPS, the first saved spot; other spot changes do not refetch.
  final first = here != null
      ? null
      : await ref.watch(
          mySpotsProvider.selectAsync(
            (s) => s.isEmpty ? null : (lat: s.first.lat, lng: s.first.lng),
          ),
        );
  final ({double lat, double lng}) at = here != null
      ? (lat: here.lat, lng: here.lng)
      : first ?? ref.read(fallbackPointProvider);
  try {
    final c = await api.conditions(at.lat, at.lng);
    return c?.stamped(DateTime.now());
  } on Exception {
    return null;
  }
});

/// Where the forecast is for when the phone's position isn't known: the
/// first saved spot, or the fallback city. Null when it is for here (or the
/// position is still being read).
typedef ForecastElsewhere = ({String? spot, bool dubai});

final forecastElsewhereProvider = Provider<ForecastElsewhere?>((ref) {
  final fix = ref.watch(devicePositionProvider).value;
  if (fix == null || fix.position != null) return null;
  final spots = ref.watch(realDataProvider)
      ? ref.watch(mySpotsProvider).value ?? const <MySpot>[]
      : const <MySpot>[];
  return (
    spot: spots.firstOrNull?.label,
    dubai: ref.watch(fallbackPointProvider) == dubaiPoint,
  );
});

/// Where Today's moon and sun times are for: the phone, else the first
/// saved spot, else the default point. Worked out on the phone only.
final skyPointProvider = Provider<({double lat, double lng})>((ref) {
  final here = ref.watch(devicePositionProvider).value?.position;
  if (here != null) return (lat: here.lat, lng: here.lng);
  // Own spots only with real data, as on Today (no idle stream otherwise).
  final spots = ref.watch(realDataProvider) && !ref.watch(prototypeModeProvider)
      ? ref.watch(mySpotsProvider).value ?? const <MySpot>[]
      : const <MySpot>[];
  if (spots.isNotEmpty) return (lat: spots.first.lat, lng: spots.first.lng);
  return ref.watch(fallbackPointProvider);
});

/// The forecast at one place (a spot or public place page). Null when the
/// flag is off, offline or without a backend. The server rounds the point
/// to a 0.1 degree cell and does not store it.
final conditionsAtProvider = FutureProvider.autoDispose
    .family<LiveConditions?, ({double lat, double lng})>((ref, at) async {
      final api = ref.watch(conditionsApiProvider);
      final flags = await ref.watch(enabledFlagsProvider.future);
      if (api == null || !flags.contains('conditions.open_meteo')) return null;
      try {
        final c = await api.conditions(at.lat, at.lng);
        return c?.stamped(DateTime.now());
      } on Exception {
        return null;
      }
    });

/// Published public places in the app language (anyone can browse). Empty
/// offline or without a backend.
final publicPlacesProvider = FutureProvider<List<PublicPlace>>((ref) async {
  final api = ref.watch(conditionsApiProvider);
  if (api == null) return const [];
  final locale = await ref.watch(localeProvider.future);
  try {
    return await api.publicPlaces(locale.languageCode);
  } on Exception {
    return const [];
  }
});

/// Community RPCs; overridden in main() when Supabase is configured.
final communityApiProvider = Provider<CommunityApi?>((ref) => null);

/// The live community (real posts) shows for signed-in members once the
/// community.posts flag is on; everyone else keeps the sample feed.
final liveCommunityProvider = Provider<bool>((ref) {
  if (ref.watch(communityApiProvider) == null) return false;
  if (!ref.watch(realDataProvider)) return false;
  return ref.watch(enabledFlagsProvider).value?.contains('community.posts') ??
      false;
});

/// Published articles (Learn). Null when the backend is not configured.
final articlesApiProvider = Provider<ArticlesApi?>((ref) => null);

/// Notification inbox. Null when the backend is not configured.
final notificationsApiProvider = Provider<NotificationsApi?>((ref) => null);

/// Support tickets. Null when the backend is not configured.
final supportApiProvider = Provider<SupportApi?>((ref) => null);

/// Opens a web page outside the app (legal pages). Overridden in tests.
final linkOpenerProvider = Provider<Future<void> Function(Uri)>(
  (ref) => (uri) async {},
);

/// Shops and offers. Null when the backend is not configured.
final shopsApiProvider = Provider<ShopsApi?>((ref) => null);

/// Live shops and offers show once the shops.offers flag is on (anyone can
/// browse; claiming needs sign-in). Until then, samples.
final liveShopsProvider = Provider<bool>((ref) {
  if (ref.watch(shopsApiProvider) == null) return false;
  return ref.watch(enabledFlagsProvider).value?.contains('shops.offers') ??
      false;
});

/// Reserve online, pay at the shop (S10). Null when the backend is not
/// configured.
final ordersApiProvider = Provider<OrdersApi?>((ref) => null);

/// Products and reservations show once both shops.offers and commerce.orders
/// are on. No payments go through the app.
final liveOrdersProvider = Provider<bool>((ref) {
  if (ref.watch(ordersApiProvider) == null || !ref.watch(liveShopsProvider)) {
    return false;
  }
  return ref.watch(enabledFlagsProvider).value?.contains('commerce.orders') ??
      false;
});

/// Club events. Null when the backend is not configured.
final eventsApiProvider = Provider<EventsApi?>((ref) => null);

/// Live club events show once the clubs.events flag is on (anyone can
/// browse; taking part needs sign-in). Until then, samples.
final liveEventsProvider = Provider<bool>((ref) {
  if (ref.watch(eventsApiProvider) == null) return false;
  return ref.watch(enabledFlagsProvider).value?.contains('clubs.events') ??
      false;
});
