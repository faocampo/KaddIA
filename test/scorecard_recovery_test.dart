import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaddia/src/round/file_round_repository.dart';
import 'package:kaddia/src/round/shot.dart';

void main() {
  late Directory directory;
  FileRoundRepository open() => FileRoundRepository(() async => directory);

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('kaddia_score_test_');
  });
  tearDown(() => directory.delete(recursive: true));

  test(
    'plays 9 offline holes, relaunches mid-round and recovers final card',
    () async {
      var store = open();
      final round = await store.startRound(9);
      for (var hole = 1; hole <= round.holeCount; hole++) {
        final pending = (await store.beginShot(
          round.id,
          Club.driver,
        )).pendingShot!;
        expect(pending.hole, hole);
        if (hole == 1) {
          await store.recordShotOrigin(round.id, pending.id, ShotPoint(0, 0));
        }
        await store.completeShot(
          round.id,
          pending.id,
          hole == 1 ? ShotPoint(0, 0.001) : null,
        );
        await store.setPutts(round.id, hole, 2);
        await store.setPutts(round.id, hole, 2);
        await store.closeHole(round.id, hole);
        if (hole == 4 || hole == 9) {
          store = open();
          final recovered = (await store.loadActiveRound())!;
          expect(recovered.id, round.id);
          expect(recovered.shots, hasLength(hole));
          expect(recovered.totalScore, hole * 3);
          expect(recovered.finished, hole == 9);
          expect(recovered.currentHole, hole == 9 ? 9 : 5);
          final retried = await store.closeHole(round.id, hole);
          expect(retried.currentHole, recovered.currentHole);
          expect(retried.totalScore, recovered.totalScore);
        }
      }

      final finalCard = (await open().loadActiveRound())!;
      expect(finalCard.finished, isTrue);
      expect(finalCard.putts.values.reduce((a, b) => a + b), 18);
      expect(finalCard.totalScore, 27);
      expect(
        finalCard.distancesByClub[Club.driver]!.single,
        closeTo(111.2, 0.2),
      );
    },
  );

  test(
    'reviewing a closed hole corrects its score but never moves play backward',
    () async {
      var store = open();
      final round = await store.startRound(9);
      final pending = (await store.beginShot(
        round.id,
        Club.driver,
      )).pendingShot!;
      await store.recordShotOrigin(round.id, pending.id, ShotPoint(0, 0));
      await store.completeShot(round.id, pending.id, ShotPoint(0, 0.001));
      await store.setPutts(round.id, 1, 3);
      await store.closeHole(round.id, 1);

      store = open();
      await store.setPutts(round.id, 1, 2);
      final corrected = await store.correctShot(
        round.id,
        pending.id,
        Club.iron7,
      );
      expect(corrected.currentHole, 2);
      expect(corrected.isHoleClosed(1), isTrue);
      expect(corrected.scoreFor(1), 3);
      expect(corrected.distancesByClub[Club.driver], isNull);
      expect(
        corrected.distancesByClub[Club.iron7]!.single,
        closeTo(111.2, 0.2),
      );

      await store.correctShot(round.id, pending.id, null);
      await store.correctShot(round.id, pending.id, null);
      final after = (await open().loadActiveRound())!;
      expect(after.scoreFor(1), 2);
      expect(after.totalScore, 2);
      expect(after.distancesByClub, isEmpty);
    },
  );

  test('cannot close empty or pending holes and cannot skip one', () async {
    final store = open();
    final round = await store.startRound(18);
    await expectLater(store.closeHole(round.id, 1), throwsFormatException);
    await expectLater(store.closeHole(round.id, 2), throwsFormatException);
    await store.setPutts(round.id, 1, 1);
    await store.beginShot(round.id, Club.iron7);
    await expectLater(store.closeHole(round.id, 1), throwsFormatException);
    expect((await open().loadActiveRound())!.currentHole, 1);
  });

  test('reads the old shot snapshot and keeps its pending identity', () async {
    await File.fromUri(directory.uri.resolve('active_round.json'))
        .writeAsString(
          '{"version":2,"id":"old","holeCount":9,"currentHole":1,"shots":[],'
          '"pendingShot":{"id":"old-shot","hole":1,"club":"driver"}}',
        );
    final store = open();
    final imported = (await store.loadActiveRound())!;
    expect(imported.pendingShot!.id, 'old-shot');
    expect(imported.putts, isEmpty);
    await store.completeShot('old', 'old-shot', null);
    await store.setPutts('old', 1, 1);
    await store.closeHole('old', 1);
    final reopened = (await open().loadActiveRound())!;
    expect(reopened.shots.single.id, 'old-shot');
    expect(reopened.scoreFor(1), 2);
    expect(reopened.currentHole, 2);
  });
}
