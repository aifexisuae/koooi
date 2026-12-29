import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/data_providers.dart';
import '../../data/place_namer.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/labels.dart';
import 'planner_state.dart';

/// A place in words; [near] when it is only roughly where the phone is.
typedef PlaceLabel = ({String name, bool near});

extension PlaceLabelText on PlaceLabel {
  String text(AppLocalizations l) => near ? l.nearDistrict(name) : name;
}

/// What to call the phone's position: its town or area, else its district,
/// else the forecast square's rough position (at sea, or offline). Null
/// while there is no position or it is still being looked up.
PlaceLabel? herePlace(BuildContext context, WidgetRef ref) {
  final at = ref.watch(devicePositionProvider).value?.position;
  if (at == null) return null;
  final name = ref.watch(placeNameProvider(at));
  if (name.value case final n?) return (name: n, near: false);
  final district = ref.watch(locatedDistrictProvider);
  if (district.value case final d?) return (name: d.name, near: true);
  if (name.isLoading || district.isLoading) return null;
  final fmt = Fmt(context);
  // One left-to-right run, so Arabic keeps latitude first.
  return (
    name: '\u2066${fmt.number(at.lat)}°, ${fmt.number(at.lng)}°\u2069',
    near: true,
  );
}

/// The place the planner's forecast is for.
PlaceLabel? forecastPlace(BuildContext context, WidgetRef ref) {
  final l = AppLocalizations.of(context);
  if (ref.watch(plannerPlaceProvider) case final p?) {
    return (name: p.label, near: false);
  }
  if (ref.watch(forecastElsewhereProvider) case final e?) {
    return (
      name: e.spot ?? (e.dubai ? l.placeDubai : l.placeKochi),
      near: false,
    );
  }
  return herePlace(context, ref);
}
