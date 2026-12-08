import 'package:supabase_flutter/supabase_flutter.dart';

/// A live offer from a verified shop, in the reader's language (falls back
/// to English or Malayalam when the shop hasn't translated it).
class LiveOffer {
  const LiveOffer({
    required this.id,
    required this.shopSlug,
    required this.shopName,
    required this.districtName,
    required this.title,
    required this.textLocale,
    required this.endsAt,
    required this.fulfilment,
    required this.sponsored,
    required this.soldOut,
    this.details,
    this.terms,
    this.price,
    this.originalPrice,
  });

  factory LiveOffer.fromJson(Map<String, dynamic> j) => LiveOffer(
    id: j['id'] as String,
    shopSlug: j['shop_slug'] as String,
    shopName: j['shop_name'] as String? ?? '',
    districtName: j['district_name'] as String? ?? '',
    title: j['title'] as String? ?? '',
    textLocale: j['text_locale'] as String? ?? 'en',
    details: j['details'] as String?,
    terms: j['terms'] as String?,
    price: (j['price'] as num?)?.toDouble(),
    originalPrice: (j['original_price'] as num?)?.toDouble(),
    endsAt: DateTime.parse(j['ends_at'] as String),
    fulfilment: j['fulfilment'] as String? ?? 'pickup',
    sponsored: j['sponsored'] as bool? ?? false,
    soldOut: j['sold_out'] as bool? ?? false,
  );

  final String id;
  final String shopSlug;
  final String shopName;
  final String districtName;
  final String title;
  final String textLocale;
  final String? details;
  final String? terms;
  final double? price;
  final double? originalPrice;
  final DateTime endsAt;
  final String fulfilment;
  final bool sponsored;
  final bool soldOut;
}

class LiveShop {
  const LiveShop({
    required this.slug,
    required this.name,
    required this.districtName,
    required this.liveOffers,
    this.hours,
  });

  factory LiveShop.fromJson(Map<String, dynamic> j) => LiveShop(
    slug: j['slug'] as String,
    name: j['name'] as String? ?? '',
    districtName: j['district_name'] as String? ?? '',
    hours: j['hours'] as String?,
    liveOffers: (j['live_offers'] as num?)?.toInt() ?? 0,
  );

  final String slug;
  final String name;
  final String districtName;
  final String? hours;
  final int liveOffers;
}

/// A claim of mine. The code itself is never stored in clear; only its
/// last two characters come back as a hint.
class MyClaim {
  const MyClaim({
    required this.id,
    required this.shopName,
    required this.title,
    required this.state,
    required this.codeHint,
    required this.expiresAt,
  });

  factory MyClaim.fromJson(Map<String, dynamic> j) => MyClaim(
    id: j['id'] as String,
    shopName: j['shop_name'] as String? ?? '',
    title: j['title'] as String? ?? '',
    state: j['state'] as String? ?? 'claimed',
    codeHint: j['code_hint'] as String? ?? '',
    expiresAt: DateTime.parse(j['expires_at'] as String),
  );

  final String id;
  final String shopName;
  final String title;

  /// claimed, redeemed, expired or cancelled.
  final String state;
  final String codeHint;
  final DateTime expiresAt;
}

/// A freshly issued code, shown once.
typedef ClaimCode = ({String claimId, String code, DateTime expiresAt});

enum ClaimProblem { already, unavailable }

class ClaimException implements Exception {
  const ClaimException(this.problem);
  final ClaimProblem problem;
}

/// Shops and offers RPCs (FR-10/11). Rules (flag, verification, limits,
/// single use) are all on the server.
abstract class ShopsApi {
  Future<List<LiveOffer>> offers(String locale);
  Future<List<LiveShop>> shops(String locale);
  Future<ClaimCode> claim(String offerId);
  Future<List<MyClaim>> myClaims(String locale);
  Future<String> newCode(String claimId);
  Future<void> cancel(String claimId);
}

class SupabaseShopsApi implements ShopsApi {
  SupabaseShopsApi(this._client);
  final SupabaseClient _client;

  List<Map<String, dynamic>> _rows(dynamic data) =>
      (data as List).cast<Map<String, dynamic>>();

  @override
  Future<List<LiveOffer>> offers(String locale) async =>
      _rows(await _client.rpc('list_offers', params: {'p_locale': locale}))
          .map(LiveOffer.fromJson)
          .toList();

  @override
  Future<List<LiveShop>> shops(String locale) async =>
      _rows(await _client.rpc('list_shops', params: {'p_locale': locale}))
          .map(LiveShop.fromJson)
          .toList();

  @override
  Future<ClaimCode> claim(String offerId) async {
    try {
      final row = _rows(
        await _client.rpc('claim_offer', params: {'p_offer': offerId}),
      ).first;
      return (
        claimId: row['claim_id'] as String,
        code: row['code'] as String,
        expiresAt: DateTime.parse(row['expires_at'] as String),
      );
    } on PostgrestException catch (e) {
      throw ClaimException(
        e.code == '23505' ? ClaimProblem.already : ClaimProblem.unavailable,
      );
    }
  }

  @override
  Future<List<MyClaim>> myClaims(String locale) async =>
      _rows(await _client.rpc('my_claims', params: {'p_locale': locale}))
          .map(MyClaim.fromJson)
          .toList();

  @override
  Future<String> newCode(String claimId) async {
    try {
      return await _client.rpc(
        'reissue_claim_code',
        params: {'p_claim': claimId},
      ) as String;
    } on PostgrestException {
      throw const ClaimException(ClaimProblem.unavailable);
    }
  }

  @override
  Future<void> cancel(String claimId) =>
      _client.rpc('cancel_claim', params: {'p_claim': claimId});
}
