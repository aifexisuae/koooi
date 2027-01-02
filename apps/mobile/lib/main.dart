import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'core/env.dart';
import 'data/articles_api.dart';
import 'data/catch_photos.dart';
import 'data/checklist_api.dart';
import 'data/recap_ground.dart';
import 'data/regulations_api.dart';
import 'data/community_api.dart';
import 'data/conditions_api.dart';
import 'data/data_providers.dart';
import 'data/device_location.dart';
import 'data/diary_api.dart';
import 'data/home_place.dart';
import 'data/local_db.dart';
import 'data/map_tiles.dart';
import 'data/nav_providers.dart';
import 'data/notifications_api.dart';
import 'data/push_messaging.dart';
import 'data/support_api.dart';
import 'data/events_api.dart';
import 'data/fish_id_api.dart';
import 'data/gear_api.dart';
import 'data/groups_api.dart';
import 'features/groups/group_ui.dart';
import 'data/orders_api.dart';
import 'data/place_namer.dart';
import 'data/shops_api.dart';
import 'features/account/account_providers.dart';
import 'features/account/auth_repository.dart';
import 'features/notifications/push_controller.dart';
import 'features/trip/checklist_screens.dart';
import 'features/regulations/regulations_screen.dart';
import 'features/trip/recap_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initPhotoFolder();

  // Sign-in needs Supabase settings from env.json; without them the app runs
  // in guest mode and the account screen says sign-in is not available yet.
  AuthRepository auth = const UnavailableAuthRepository();
  DiaryApi? diary;
  ConditionsApi? conditions;
  CommunityApi? community;
  ArticlesApi? articles;
  NotificationsApi? notifications;
  SupportApi? support;
  GroupsApi? groups;
  ShopsApi? shops;
  OrdersApi? orders;
  final db = LocalDb();
  EventsApi? events;
  FishIdApi? fishId;
  GearApi? gear;
  PushMessaging? push;
  ChecklistApi? checklists;
  RegulationsApi? regulations;
  TownSearch? towns;
  if (Env.authConfigured) {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabasePublishableKey,
    );
    auth = SupabaseAuthRepository(Supabase.instance.client);
    diary = SupabaseDiaryApi(Supabase.instance.client);
    conditions = SupabaseConditionsApi(Supabase.instance.client);
    community = SupabaseCommunityApi(Supabase.instance.client);
    articles = SupabaseArticlesApi(Supabase.instance.client);
    notifications = SupabaseNotificationsApi(Supabase.instance.client);
    support = SupabaseSupportApi(Supabase.instance.client);
    groups = SupabaseGroupsApi(Supabase.instance.client, db);
    shops = SupabaseShopsApi(Supabase.instance.client);
    orders = SupabaseOrdersApi(Supabase.instance.client);
    events = SupabaseEventsApi(Supabase.instance.client);
    fishId = SupabaseFishIdApi(Supabase.instance.client);
    gear = SupabaseGearApi(Supabase.instance.client);
    // Push needs this platform's Firebase settings in env.json (S13-04).
    push = await FirebasePushMessaging.create();
    checklists = SupabaseChecklistApi(Supabase.instance.client);
    regulations = SupabaseRegulationsApi(Supabase.instance.client);
    towns = SupabaseTownSearch(Supabase.instance.client);
  }

  // Vector map with labels in the app language and offline areas.
  final tiles = OfflineTileStore(OfflineTileStore.defaultRoot);

  runApp(
    ProviderScope(
      overrides: [
        localDbProvider.overrideWithValue(db),
        authRepositoryProvider.overrideWithValue(auth),
        diaryApiProvider.overrideWithValue(diary),
        conditionsApiProvider.overrideWithValue(conditions),
        deviceLocationProvider.overrideWithValue(
          const GeolocatorDeviceLocation(),
        ),
        placeNamerProvider.overrideWithValue(const PhonePlaceNamer()),
        townSearchProvider.overrideWithValue(towns),
        communityApiProvider.overrideWithValue(community),
        articlesApiProvider.overrideWithValue(articles),
        notificationsApiProvider.overrideWithValue(notifications),
        pushMessagingProvider.overrideWithValue(push),
        supportApiProvider.overrideWithValue(support),
        groupsApiProvider.overrideWithValue(groups),
        linkOpenerProvider.overrideWithValue(
          (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
        ),
        shopsApiProvider.overrideWithValue(shops),
        ordersApiProvider.overrideWithValue(orders),
        eventsApiProvider.overrideWithValue(events),
        fishIdApiProvider.overrideWithValue(fishId),
        gearApiProvider.overrideWithValue(gear),
        checklistApiProvider.overrideWithValue(checklists),
        regulationsApiProvider.overrideWithValue(regulations),
        offlineTileStoreProvider.overrideWithValue(tiles),
        mapStyleLoaderProvider.overrideWithValue(
          OpenFreeMapStyleLoader(tiles, KoooiMapClient(tiles)),
        ),
        recapGroundLoaderProvider.overrideWithValue(
          SatelliteGroundLoader(
            tiles,
            KoooiMapClient(tiles),
            // The phone may clear this when it runs low on space.
            cacheFolder: () async => Directory(
              '${(await getApplicationCacheDirectory()).path}/satellite',
            ).create(recursive: true),
          ),
        ),
      ],
      child: const KoooiApp(),
    ),
  );
}
