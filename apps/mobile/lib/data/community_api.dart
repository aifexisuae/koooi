import 'package:supabase_flutter/supabase_flutter.dart';

/// One public community post (FR-08): the server's public snapshot only.
class FeedPost {
  const FeedPost({
    required this.id,
    required this.kind,
    required this.districtName,
    required this.createdAt,
    this.authorName,
    this.isMine = false,
    this.waterType,
    this.speciesSlug,
    this.speciesName,
    this.body,
    this.weightG,
    this.lengthMm,
    this.released = false,
    this.photos = const [],
    this.likes = 0,
    this.comments = 0,
    this.liked = false,
    this.following = false,
  });

  factory FeedPost.fromJson(Map<String, dynamic> j) => FeedPost(
    id: j['id'] as String,
    kind: j['kind'] as String? ?? 'story',
    authorName: j['author_name'] as String?,
    isMine: j['is_mine'] == true,
    districtName: j['district_name'] as String? ?? '',
    waterType: j['water_type'] as String?,
    speciesSlug: j['species_slug'] as String?,
    speciesName: j['species_name'] as String?,
    body: j['body'] as String?,
    weightG: (j['weight_g'] as num?)?.toInt(),
    lengthMm: (j['length_mm'] as num?)?.toInt(),
    released: j['released'] == true,
    photos: [for (final p in (j['photos'] as List?) ?? const []) '$p'],
    likes: (j['likes'] as num?)?.toInt() ?? 0,
    comments: (j['comments'] as num?)?.toInt() ?? 0,
    liked: j['liked'] == true,
    following: j['following'] == true,
    createdAt: DateTime.parse(j['created_at'] as String),
  );

  final String id;
  final String kind;
  final String? authorName;
  final bool isMine;
  final String districtName;
  final String? waterType;
  final String? speciesSlug;
  final String? speciesName;
  final String? body;
  final int? weightG;
  final int? lengthMm;
  final bool released;

  /// Storage paths; turn into links with [CommunityApi.photoUrls].
  final List<String> photos;
  final int likes;
  final int comments;
  final bool liked;
  final bool following;
  final DateTime createdAt;

  FeedPost copyWith({
    bool? liked,
    int? likes,
    bool? following,
    int? comments,
  }) => FeedPost(
    id: id,
    kind: kind,
    authorName: authorName,
    isMine: isMine,
    districtName: districtName,
    waterType: waterType,
    speciesSlug: speciesSlug,
    speciesName: speciesName,
    body: body,
    weightG: weightG,
    lengthMm: lengthMm,
    released: released,
    photos: photos,
    likes: likes ?? this.likes,
    comments: comments ?? this.comments,
    liked: liked ?? this.liked,
    following: following ?? this.following,
    createdAt: createdAt,
  );
}

class FeedComment {
  const FeedComment({
    required this.id,
    required this.body,
    required this.createdAt,
    this.authorName,
    this.isMine = false,
  });

  factory FeedComment.fromJson(Map<String, dynamic> j) => FeedComment(
    id: j['id'] as String,
    authorName: j['author_name'] as String?,
    isMine: j['is_mine'] == true,
    body: j['body'] as String? ?? '',
    createdAt: DateTime.parse(j['created_at'] as String),
  );

  final String id;
  final String? authorName;
  final bool isMine;
  final String body;
  final DateTime createdAt;
}

/// A district for the story picker (region code and local name).
typedef DistrictChoice = ({String code, String name});

/// Community RPCs. Every rule (flag, blocks, limits, ownership) is on the
/// server; this only moves data.
abstract class CommunityApi {
  Future<List<FeedPost>> feed(String locale, {bool following = false});
  Future<Map<String, String>> photoUrls(List<String> paths);
  Future<void> setLike(String postId, bool on);
  Future<void> setFollow(String postId, bool on);
  Future<List<FeedComment>> comments(String postId);
  Future<void> addComment(String postId, String body);
  Future<void> report(String kind, String id, String reason);
  Future<void> block(String kind, String id);
  Future<void> publishStory(String body, String regionCode, String locale);
  Future<List<DistrictChoice>> districts(String locale);
}

class SupabaseCommunityApi implements CommunityApi {
  SupabaseCommunityApi(this._client);
  final SupabaseClient _client;

  List<Map<String, dynamic>> _rows(dynamic data) =>
      (data as List).cast<Map<String, dynamic>>();

  @override
  Future<List<FeedPost>> feed(String locale, {bool following = false}) async =>
      _rows(
        await _client.rpc(
          'get_feed',
          params: {'p_locale': locale, 'p_following': following, 'p_limit': 30},
        ),
      ).map(FeedPost.fromJson).toList();

  @override
  Future<Map<String, String>> photoUrls(List<String> paths) async {
    if (paths.isEmpty) return const {};
    final signed = await _client.storage
        .from('post-photos')
        .createSignedUrlsResult(paths, 3600);
    return {
      for (final s in signed.whereType<SignedUrlSuccess>()) s.path: s.signedUrl,
    };
  }

  @override
  Future<void> setLike(String postId, bool on) =>
      _client.rpc('set_reaction', params: {'p_post_id': postId, 'p_on': on});

  @override
  Future<void> setFollow(String postId, bool on) =>
      _client.rpc('follow_author', params: {'p_post_id': postId, 'p_on': on});

  @override
  Future<List<FeedComment>> comments(String postId) async =>
      _rows(await _client.rpc('get_comments', params: {'p_post_id': postId}))
          .map(FeedComment.fromJson)
          .toList();

  @override
  Future<void> addComment(String postId, String body) =>
      _client.rpc('add_comment', params: {'p_post_id': postId, 'p_body': body});

  @override
  Future<void> report(String kind, String id, String reason) => _client.rpc(
    'report_content',
    params: {'p_kind': kind, 'p_id': id, 'p_reason': reason},
  );

  @override
  Future<void> block(String kind, String id) =>
      _client.rpc('block_author', params: {'p_kind': kind, 'p_id': id});

  @override
  Future<void> publishStory(String body, String regionCode, String locale) =>
      _client.rpc(
        'publish_story',
        params: {
          'p_body': body,
          'p_region_code': regionCode,
          'p_locale': locale,
        },
      );

  @override
  Future<List<DistrictChoice>> districts(String locale) async => [
    for (final r in _rows(
      await _client.rpc('list_regions', params: {'p_locale': locale}),
    ))
      if (r['level'] == 'district')
        (code: r['code'] as String, name: r['name'] as String),
  ];
}
