import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_test/flutter_test.dart';
import 'package:koooi/app/theme.dart';
import 'package:koooi/ui/brand.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  TextDirection dir = TextDirection.ltr,
  String theme = 'ocean',
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildTheme(theme),
      home: Directionality(textDirection: dir, child: child),
    ),
  );
  await tester.pumpAndSettle();
}

Widget _screen() => KoooiHeroScaffold(
  hero: KoooiHero(
    leading: const HeroBackButton(),
    title: const Text('Your account'),
    actions: [
      HeroIconButton(
        icon: Icons.settings,
        tooltip: 'Settings',
        onPressed: () {},
      ),
    ],
    child: const Text('Hello'),
  ),
  children: [
    const SectionCard(
      icon: Icons.dark_mode,
      tone: TileTone.blue,
      title: 'Moon',
      child: Text('Body'),
    ),
    GroupedList(
      children: [
        GroupedTile(
          icon: Icons.badge,
          tone: TileTone.aqua,
          title: 'Display name',
          subtitle: 'Nish',
          onTap: () {},
        ),
        const GroupedTile(
          icon: Icons.logout,
          tone: TileTone.coral,
          title: 'Sign out',
          destructive: true,
        ),
      ],
    ),
    EmptyState(
      title: 'No catches yet',
      body: 'Log your first catch.',
      action: FilledButton(onPressed: () {}, child: const Text('Log')),
    ),
  ],
);

void main() {
  testWidgets('hero screen renders its parts without overflow', (tester) async {
    await _pump(tester, _screen());
    expect(tester.takeException(), isNull);
    expect(find.text('Your account'), findsOneWidget);
    expect(find.byType(EmptyPicture), findsOneWidget);
    // Only rows that open something get a chevron.
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    expect(find.byTooltip('Settings'), findsOneWidget);
  });

  testWidgets('hero buttons meet the 48 dp touch target', (tester) async {
    await _pump(tester, _screen());
    final size = tester.getSize(
      find
          .descendant(
            of: find.byType(HeroIconButton).first,
            matching: find.byType(SizedBox),
          )
          .first,
    );
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  testWidgets('right-to-left: icon tiles sit on the right', (tester) async {
    await _pump(tester, _screen(), dir: TextDirection.rtl);
    expect(tester.takeException(), isNull);
    final tile = tester.getCenter(find.byType(ToneTile).at(1));
    final title = tester.getCenter(find.text('Display name'));
    expect(tile.dx, greaterThan(title.dx));
  });

  for (final theme in ['ocean', 'electric', 'indigo', 'navy', 'premium']) {
    testWidgets('renders in the $theme theme', (tester) async {
      await _pump(tester, _screen(), theme: theme);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('welcome scene and logo render', (tester) async {
    await _pump(
      tester,
      const Scaffold(body: Column(children: [KoooiLogo(), WelcomeScene()])),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Koooi'), findsOneWidget);
  });

  testWidgets('status bar icons are light on the blue header', (tester) async {
    await pumpKoooi(tester);
    final regions = tester.widgetList<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
    );
    expect(
      regions.map((r) => r.value.statusBarIconBrightness),
      contains(Brightness.light),
    );
    expect(find.byKey(const Key('statusBarScrim')), findsOneWidget);
  });
}
