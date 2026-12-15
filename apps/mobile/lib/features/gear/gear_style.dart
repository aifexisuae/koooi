import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/gear_api.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';

/// Gear profile look (S12-03, approved mockup): dark navy cards, cyan
/// accents, green / amber / red status. The gear screens wrap themselves in
/// [gearTheme] so fields, chips and sheets follow it; the rest of the app
/// keeps its own theme.
abstract final class GearColors {
  static const background = Color(0xFF0F1C2E);
  static const card = Color(0xFF1A2F45);
  static const cyan = Color(0xFF22D3EE);
  static const cyanDeep = Color(0xFF0EA5E9);
  static const text = Color(0xFFF1F5F9);
  static const textSoft = Color(0xFFCBD5E1);
  static const muted = Color(0xFF94A3B8);
  static const faint = Color(0xFF64748B);
  static const ok = Color(0xFF10B981);
  static const soon = Color(0xFFF59E0B);
  static const overdue = Color(0xFFEF4444);
  static const hairline = Color(0x0FFFFFFF);

  static Color status(GearStatus s) => switch (s) {
    GearStatus.overdue => overdue,
    GearStatus.soon => soon,
    GearStatus.ok => ok,
  };
}

ThemeData gearTheme(BuildContext context) {
  final base = Theme.of(context);
  final scheme = ColorScheme.dark(
    primary: GearColors.cyan,
    onPrimary: GearColors.background,
    secondary: GearColors.cyan,
    onSecondary: GearColors.background,
    surface: GearColors.card,
    onSurface: GearColors.text,
    error: GearColors.overdue,
  );
  final text = base.textTheme.apply(
    bodyColor: GearColors.text,
    displayColor: GearColors.text,
  );
  final radius = BorderRadius.circular(KoooiTokens.radiusLg);
  return base.copyWith(
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: GearColors.background,
    canvasColor: GearColors.background,
    textTheme: text,
    iconTheme: const IconThemeData(color: GearColors.muted),
    dividerColor: GearColors.hairline,
    cardTheme: base.cardTheme.copyWith(
      color: GearColors.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: GearColors.hairline),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: GearColors.card,
      labelStyle: const TextStyle(color: GearColors.muted),
      hintStyle: const TextStyle(color: GearColors.faint),
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: Color(0x14FFFFFF)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: Color(0x14FFFFFF)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: GearColors.cyan, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: GearColors.cyan,
        foregroundColor: GearColors.background,
        minimumSize: const Size.fromHeight(KoooiTokens.touchTargetMin),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: GearColors.textSoft,
        side: const BorderSide(color: Color(0x1AFFFFFF)),
        minimumSize: const Size.fromHeight(KoooiTokens.touchTargetMin),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: GearColors.cyan),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: GearColors.background,
      surfaceTintColor: Colors.transparent,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: GearColors.card,
      surfaceTintColor: Colors.transparent,
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: GearColors.card,
      selectedColor: GearColors.cyan.withValues(alpha: 0.15),
      labelStyle: const TextStyle(color: GearColors.muted),
      side: const BorderSide(color: Color(0x14FFFFFF)),
      shape: const StadiumBorder(),
      checkmarkColor: GearColors.cyan,
    ),
  );
}

/// Small coloured dot for a status.
class StatusDot extends StatelessWidget {
  const StatusDot(this.status, {super.key, this.size = 8});
  final GearStatus status;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: GearColors.status(status),
      shape: BoxShape.circle,
    ),
  );
}

/// Uppercase section label in the gear look.
class GearSectionLabel extends StatelessWidget {
  const GearSectionLabel(this.text, {super.key, this.trailing, this.color});
  final String text;
  final Widget? trailing;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(
      KoooiTokens.space1,
      KoooiTokens.space3,
      KoooiTokens.space1,
      KoooiTokens.space2,
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: color ?? GearColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

IconData gearIcon(String category) => switch (category) {
  'reel' => Icons.album_outlined,
  'rod' => Icons.straighten_rounded,
  'lure' => Icons.set_meal_outlined,
  'line' => Icons.linear_scale_rounded,
  'hook' => Icons.phishing_rounded,
  'net' => Icons.grid_on_rounded,
  'boat' => Icons.directions_boat_outlined,
  _ => Icons.backpack_outlined,
};

Color gearTint(String category) => switch (category) {
  'reel' => const Color(0xFF8B5CF6),
  'rod' => GearColors.cyan,
  'lure' => const Color(0xFFFBBF24),
  'boat' => const Color(0xFF38BDF8),
  _ => GearColors.muted,
};

/// Category icon on a soft tint.
class GearIconTile extends StatelessWidget {
  const GearIconTile(this.category, {super.key, this.size = 44});
  final String category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tint = gearTint(category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.27),
      ),
      child: Icon(gearIcon(category), color: tint, size: size * 0.5),
    );
  }
}

/// Plural category name, for list sections.
String gearCategoryPlural(AppLocalizations l, String c) => switch (c) {
  'reel' => l.gearCatReel,
  'rod' => l.gearCatRod,
  'lure' => l.gearCatLure,
  'line' => l.gearCatLine,
  'hook' => l.gearCatHook,
  'net' => l.gearCatNet,
  'boat' => l.gearCatBoat,
  _ => l.gearCatOther,
};

/// Singular category name, for one item.
String gearCategoryName(AppLocalizations l, String c) => switch (c) {
  'reel' => l.gearOneReel,
  'rod' => l.gearOneRod,
  'lure' => l.gearOneLure,
  'line' => l.gearOneLine,
  'hook' => l.gearOneHook,
  'net' => l.gearOneNet,
  'boat' => l.gearOneBoat,
  _ => l.gearOneOther,
};

String lineTypeName(AppLocalizations l, String t) => switch (t) {
  'braid' => l.lineTypeBraid,
  'fluoro' => l.lineTypeFluoro,
  _ => l.lineTypeMono,
};

/// Label for a spec key: known keys are translated; others are shown as
/// the scan or the angler wrote them.
String specLabel(AppLocalizations l, String key) => switch (key) {
  'gear_ratio' => l.specGearRatio,
  'line_capacity' => l.specLineCapacity,
  'length' => l.specLength,
  'power' => l.specPower,
  'action' => l.specAction,
  'weight' => l.specWeight,
  'bearings' => l.specBearings,
  'max_drag' => l.specMaxDrag,
  'lure_weight' => l.specLureWeight,
  'line_strength' => l.specLineStrength,
  _ =>
    key.isEmpty
        ? key
        : key[0].toUpperCase() + key.substring(1).replaceAll('_', ' '),
};

String gearDate(BuildContext context, DateTime d) =>
    DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(d);

String shortDate(BuildContext context, DateTime d) =>
    DateFormat.MMMd(Localizations.localeOf(context).toString()).format(d);

/// My gear and upkeep from the server; empty without a backend.
final gearListProvider = FutureProvider.autoDispose<List<GearItem>>((
  ref,
) async {
  final api = ref.watch(gearApiProvider);
  if (api == null) return const [];
  return api.myGear();
});

final gearUpkeepProvider = FutureProvider.autoDispose<List<UpkeepItem>>((
  ref,
) async {
  final api = ref.watch(gearApiProvider);
  if (api == null) return const [];
  return api.upkeep();
});

/// Reloads the gear list and upkeep after a change.
void refreshGear(WidgetRef ref) {
  ref.invalidate(gearListProvider);
  ref.invalidate(gearUpkeepProvider);
}
