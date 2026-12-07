import 'package:material_ui/material_ui.dart';

/// Prototype models (Phase 1). These mirror the planned backend shapes
/// loosely so screens can be reviewed before Phase 3 wires real data.

/// Text stored per language. Sample content is written in Malayalam and
/// English; Hindi and Arabic fall back to English until translated content
/// exists (user content is never machine-translated silently).
class LocalText {
  const LocalText(this.en, this.ml, {this.hi, this.ar});
  final String en;
  final String ml;
  final String? hi;
  final String? ar;

  String of(Locale locale) => switch (locale.languageCode) {
    'ml' => ml,
    'hi' => hi ?? en,
    // English shown inside Arabic is isolated so punctuation and numbers
    // keep their left-to-right order.
    'ar' => ar ?? '\u2068$en\u2069',
    _ => en,
  };
}

enum WaterType { backwater, river, sea, reservoir, pond }

enum Habitat { freshwater, brackish, marine }

class Species {
  const Species({
    required this.id,
    required this.common,
    required this.malayalam,
    required this.scientific,
    required this.habitat,
    required this.colour,
  });
  final String id;

  /// Common name (English, with Hindi/Arabic where curated).
  final LocalText common;

  /// Malayalam name, always shown alongside (doc 04 §3).
  final String malayalam;
  final String scientific;
  final Habitat habitat;

  /// Placeholder tint for the photo tile until real photos are curated.
  final Color colour;
}

class Spot {
  const Spot({
    required this.id,
    required this.name,
    required this.district,
    required this.lat,
    required this.lng,
    required this.water,
    required this.access,
    this.private = false,
    this.shop = false,
  });
  final String id;
  final LocalText name;
  final LocalText district;

  /// Sample coordinates only. Public pins are rounded to locality level;
  /// private spots are visible to their owner only.
  final double lat;
  final double lng;
  final WaterType water;
  final LocalText access;
  final bool private;
  final bool shop;
}

class Catch {
  const Catch({
    required this.id,
    required this.speciesId,
    required this.spotId,
    required this.caughtAt,
    this.weightKg,
    this.lengthCm,
    this.bait,
    this.note,
    this.released = false,
  });
  final String id;
  final String speciesId;
  final String spotId;
  final DateTime caughtAt;
  final double? weightKg;
  final double? lengthCm;
  final LocalText? bait;
  final LocalText? note;
  final bool released;
}

class Post {
  const Post({
    required this.id,
    required this.author,
    required this.district,
    required this.body,
    required this.postedAt,
    required this.reactions,
    required this.comments,
    this.speciesId,
  });
  final String id;
  final String author;
  final LocalText district;
  final LocalText body;
  final DateTime postedAt;
  final int reactions;
  final int comments;
  final String? speciesId;
}

class ClubEvent {
  const ClubEvent({
    required this.id,
    required this.club,
    required this.title,
    required this.rules,
    required this.startsAt,
    required this.district,
    required this.entries,
  });
  final String id;
  final LocalText club;
  final LocalText title;
  final LocalText rules;
  final DateTime startsAt;
  final LocalText district;
  final int entries;
}

class Shop {
  const Shop({
    required this.id,
    required this.name,
    required this.district,
    required this.hours,
    required this.verified,
  });
  final String id;
  final LocalText name;
  final LocalText district;
  final String hours;
  final bool verified;
}

class Offer {
  const Offer({
    required this.id,
    required this.shopId,
    required this.title,
    required this.terms,
    required this.validUntil,
    required this.code,
    this.sponsored = false,
  });
  final String id;
  final String shopId;
  final LocalText title;
  final LocalText terms;
  final DateTime validUntil;

  /// Sample claim code. Real codes are issued and redeemed server-side.
  final String code;
  final bool sponsored;
}
