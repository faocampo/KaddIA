import 'package:flutter_test/flutter_test.dart';
import 'package:kaddia/src/round/round.dart';
import 'package:kaddia/src/round/shot.dart';
import 'package:kaddia/src/ui/kaddia_theme.dart';
import 'package:kaddia/src/ui/round_visuals.dart';
import 'package:kaddia/src/ui/scorecard.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('measured and unmeasured shot stay honest in reduced motion', (
    tester,
  ) async {
    final round = Round(id: 'fixture', holeCount: 9, currentHole: 1);
    const measured = Shot(id: 'a', hole: 1, club: Club.iron7, meters: 140.8176);
    const unmeasured = Shot(id: 'b', hole: 1, club: Club.driver, meters: null);
    Widget app(Shot shot, bool confirmed) => MaterialApp(
      theme: kaddiaTheme(),
      home: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Scaffold(
          body: HoleHero(round: round, latest: shot, confirmed: confirmed),
        ),
      ),
    );
    await tester.pumpWidget(app(measured, true));
    expect(find.text('154 yd'), findsOneWidget);
    expect(find.text('Golpe registrado'), findsOneWidget);
    await tester.pumpWidget(app(unmeasured, false));
    await tester.pumpAndSettle();
    expect(find.text('Sin distancia'), findsOneWidget);
    expect(find.text('Último golpe'), findsOneWidget);
    expect(find.text('0 yd'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'scorecard can be reviewed at 320 logical pixels and large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final round = Round(
        id: 'fixture',
        holeCount: 9,
        currentHole: 9,
        finished: true,
        putts: {for (var hole = 1; hole <= 9; hole++) hole: 2},
      );
      int? selected;
      await tester.pumpWidget(
        MaterialApp(
          theme: kaddiaTheme(),
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(1.8),
            ),
            child: Scaffold(
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Scorecard(
                    round: round,
                    reviewHole: (hole) => selected = hole,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tarjeta final'), findsOneWidget);
      expect(find.text('18'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Hoyo 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hoyo 1'));
      expect(selected, 1);
      expect(tester.takeException(), isNull);
    },
  );
}
