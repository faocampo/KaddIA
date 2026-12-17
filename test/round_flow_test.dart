import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaddia/main.dart';
import 'package:kaddia/src/round/file_round_repository.dart';
import 'package:kaddia/src/round/round.dart';
import 'package:kaddia/src/round/round_repository.dart';
import 'package:kaddia/src/round/shot.dart';
import 'package:material_ui/material_ui.dart';

/// Keep actual file IO in a real async zone while widgets use fake time.
final class ObservedRepository implements RoundRepository {
  ObservedRepository(this.inner, this.ioZone);

  final RoundRepository inner;
  final Zone ioZone;
  Future<Round?>? read;
  Future<Round>? start;
  Future<Round>? shotWrite;

  @override
  Future<Round?> loadActiveRound() {
    final future = ioZone.run(inner.loadActiveRound);
    read = future;
    return future;
  }

  @override
  Future<Round> startRound(int holeCount) {
    final future = ioZone.run(() => inner.startRound(holeCount));
    start = future;
    return future;
  }

  Future<Round> trackShot(Future<Round> Function() write) {
    final future = ioZone.run(write);
    shotWrite = future;
    return future;
  }

  @override
  Future<Round> beginShot(String roundId, Club club) =>
      trackShot(() => inner.beginShot(roundId, club));

  @override
  Future<Round> recordShotOrigin(
    String roundId,
    String shotId,
    ShotPoint origin,
  ) => trackShot(() => inner.recordShotOrigin(roundId, shotId, origin));

  @override
  Future<Round> completeShot(String roundId, String shotId, ShotPoint? end) =>
      trackShot(() => inner.completeShot(roundId, shotId, end));
}

void main() {
  testWidgets('start offline, dispose the app, then relaunch and resume', (
    tester,
  ) async {
    late Zone ioZone;
    final directory = (await tester.runAsync(() async {
      ioZone = Zone.current;
      return Directory.systemTemp.createTemp('kaddia_ui_test_');
    }))!;
    addTearDown(() => directory.delete(recursive: true));

    ObservedRepository newStore() =>
        ObservedRepository(FileRoundRepository(() async => directory), ioZone);
    const ioTimeout = Duration(seconds: 10);

    final firstStore = newStore();
    await tester.pumpWidget(KaddiaApp(repository: firstStore));
    expect(
      await tester.runAsync(() => firstStore.read!.timeout(ioTimeout)),
      isNull,
    );
    await tester.pumpAndSettle();
    expect(find.text('Jugar 9 hoyos'), findsOneWidget);
    expect(find.text('Jugar 18 hoyos'), findsOneWidget);

    await tester.tap(find.text('Jugar 18 hoyos'));
    final original = await tester.runAsync(
      () => firstStore.start!.timeout(ioTimeout),
    );
    expect(original?.holeCount, 18);
    await tester.pumpAndSettle();
    expect(find.text('Vuelta iniciada'), findsOneWidget);
    expect(find.text('Hoyo 1 de 18'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    final reopenedStore = newStore();
    await tester.pumpWidget(KaddiaApp(repository: reopenedStore));
    final recovered = await tester.runAsync(
      () => reopenedStore.read!.timeout(ioTimeout),
    );
    expect(recovered?.id, original?.id);
    expect(recovered?.holeCount, 18);
    expect(recovered?.currentHole, 1);
    await tester.pumpAndSettle();
    expect(find.text('Vuelta recuperada'), findsOneWidget);
    expect(find.text('Hoyo 1 de 18'), findsOneWidget);
    expect(find.text('Jugar 9 hoyos'), findsNothing);
    expect(find.text('Jugar 18 hoyos'), findsNothing);

    await tester.tap(find.byType(DropdownButton<Club>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Driver').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ya pegué'));
    final pending = await tester.runAsync(
      () => reopenedStore.shotWrite!.timeout(ioTimeout),
    );
    await tester.pumpAndSettle();
    expect(pending?.pendingShot?.club, Club.driver);
    expect(find.text('Golpe pendiente · Driver'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    final withPending = newStore();
    await tester.pumpWidget(KaddiaApp(repository: withPending));
    await tester.runAsync(() => withPending.read!.timeout(ioTimeout));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Llegué a la pelota'));
    final saved = await tester.runAsync(
      () => withPending.shotWrite!.timeout(ioTimeout),
    );
    await tester.pumpAndSettle();
    expect(saved?.shots.single.id, pending?.pendingShot?.id);
    expect(find.text('Golpes del hoyo: 1'), findsOneWidget);
    expect(find.text('Sin distancia'), findsOneWidget);
  });
}
