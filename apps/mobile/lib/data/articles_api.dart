import 'package:supabase_flutter/supabase_flutter.dart';

/// A published article in the reader's language (English fallback).
class ArticleSummary {
  const ArticleSummary({
    required this.slug,
    required this.topic,
    required this.title,
    required this.locale,
    required this.publishedAt,
    this.summary,
  });

  factory ArticleSummary.fromJson(Map<String, dynamic> j) => ArticleSummary(
    slug: j['slug'] as String,
    topic: j['topic'] as String? ?? 'guide',
    title: j['title'] as String? ?? '',
    summary: j['summary'] as String?,
    locale: j['locale'] as String? ?? 'en',
    publishedAt: DateTime.parse(j['published_at'] as String),
  );

  final String slug;
  final String topic;
  final String title;
  final String? summary;
  final String locale;
  final DateTime publishedAt;
}

class Article extends ArticleSummary {
  const Article({
    required super.slug,
    required super.topic,
    required super.title,
    required super.locale,
    required super.publishedAt,
    required this.paragraphs,
    super.summary,
  });

  factory Article.fromJson(Map<String, dynamic> j) {
    final s = ArticleSummary.fromJson(j);
    return Article(
      slug: s.slug,
      topic: s.topic,
      title: s.title,
      summary: s.summary,
      locale: s.locale,
      publishedAt: s.publishedAt,
      paragraphs: [
        for (final p in ((j['body'] as String?) ?? '').split(
          RegExp(r'\n\s*\n'),
        ))
          if (p.trim().isNotEmpty) p.trim(),
      ],
    );
  }

  /// Plain text only; shown as Text widgets, never as HTML.
  final List<String> paragraphs;
}

/// Read-only access to published articles (FR-16). Anyone can read.
abstract class ArticlesApi {
  Future<List<ArticleSummary>> list(String locale);
  Future<Article?> get(String slug, String locale);
}

class SupabaseArticlesApi implements ArticlesApi {
  SupabaseArticlesApi(this._client);
  final SupabaseClient _client;

  @override
  Future<List<ArticleSummary>> list(String locale) async {
    final rows = await _client.rpc(
      'list_articles',
      params: {'p_locale': locale},
    );
    return [
      for (final r in (rows as List? ?? const []))
        ArticleSummary.fromJson(Map<String, dynamic>.from(r as Map)),
    ];
  }

  @override
  Future<Article?> get(String slug, String locale) async {
    final rows = await _client.rpc(
      'get_article',
      params: {'p_slug': slug, 'p_locale': locale},
    );
    final list = rows as List? ?? const [];
    if (list.isEmpty) return null;
    return Article.fromJson(Map<String, dynamic>.from(list.first as Map));
  }
}
