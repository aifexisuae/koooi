import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/data/articles_api.dart';
import 'package:koooi/data/data_providers.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

class FakeArticlesApi implements ArticlesApi {
  final asked = <String>[];

  @override
  Future<List<ArticleSummary>> list(String locale) async {
    asked.add(locale);
    return [
      ArticleSummary(
        slug: 'tides-101',
        topic: 'guide',
        title: 'Tides 101',
        summary: 'Read the tide',
        locale: 'en',
        publishedAt: DateTime.utc(2026, 12, 1),
      ),
    ];
  }

  @override
  Future<Article?> get(String slug, String locale) async => Article.fromJson({
    'slug': slug,
    'topic': 'guide',
    'title': 'Tides 101',
    'summary': 'Read the tide',
    'locale': 'en',
    'published_at': '2026-12-01T00:00:00Z',
    'body': 'First paragraph.\n\nSecond <b>paragraph</b>.',
  });
}

void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  test('splits the body into plain paragraphs', () {
    final a = Article.fromJson({
      'slug': 'a',
      'title': 'A',
      'published_at': '2026-12-01T00:00:00Z',
      'body': 'One\n\n\nTwo\n  \nThree',
    });
    expect(a.paragraphs, ['One', 'Two', 'Three']);
  });

  testWidgets('community opens Learn, list and article', (tester) async {
    final api = FakeArticlesApi();
    await pumpKoooi(
      tester,
      overrides: [articlesApiProvider.overrideWithValue(api)],
    );
    await tester.tap(find.byIcon(Icons.forum_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('openLearn')));
    await settle(tester);
    expect(api.asked, ['en']);
    expect(find.byKey(const Key('article-tides-101')), findsOneWidget);

    await tester.tap(find.byKey(const Key('article-tides-101')));
    await settle(tester);
    expect(find.text('First paragraph.'), findsOneWidget);
    // Markup stays as text: nothing is rendered as HTML.
    expect(find.text('Second <b>paragraph</b>.'), findsOneWidget);
  });

  testWidgets('Learn without a backend shows the empty note', (tester) async {
    await pumpKoooi(tester, route: '/learn');
    await settle(tester);
    expect(find.text('No articles yet. Check back soon.'), findsOneWidget);
  });
}
