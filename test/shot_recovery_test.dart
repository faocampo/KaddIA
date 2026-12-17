import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaddia/src/round/file_round_repository.dart';
import 'package:kaddia/src/round/shot.dart';

void main() {
  late Directory directory;
  FileRoundRepository open() => FileRoundRepository(() async => directory);

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('kaddia_shot_test_');
  });
  tearDown(() => directory.delete(recursive: true));

  test(
    'recovers pending after restart and completes exactly once without GPS',
    () async {
      final original = open();
      final round = await original.startRound(9);
      final begins = await Future.wait([
        original.beginShot(round.id, Club.iron7),
        original.beginShot(round.id, Club.driver),
      ]);
      final pending = begins.first.pendingShot!;
      expect(begins.last.pendingShot!.id, pending.id);
      expect(pending.club, Club.iron7);
      expect(pending.hole, 1);

      final restarted = open();
      final recovered = (await restarted.loadActiveRound())!;
      expect(recovered.pendingShot!.id, pending.id);
      expect(recovered.shots, isEmpty);
      final finished = await restarted.completeShot(round.id, pending.id, null);
      expect(finished.shots.single.meters, isNull);
      expect(finished.pendingShot, isNull);

      final reopenedAfterWrite = open();
      final retried = await reopenedAfterWrite.completeShot(
        round.id,
        pending.id,
        ShotPoint(-34, -58),
      );
      expect(retried.shots.single.id, pending.id);
      expect(retried.shots.single.meters, isNull);
      expect(retried.pendingShot, isNull);
      expect(directory.listSync(), hasLength(1));
    },
  );

  test(
    'valid pair measures distance and only stores the distance on completion',
    () async {
      final store = open();
      final round = await store.startRound(18);
      final pending = (await store.beginShot(
        round.id,
        Club.driver,
      )).pendingShot!;
      await store.recordShotOrigin(round.id, pending.id, ShotPoint(0, 0));
      final recovered = open();
      final result = await recovered.completeShot(
        round.id,
        pending.id,
        ShotPoint(0, 0.001),
      );
      expect(result.shots.single.meters, closeTo(111.2, 0.2));
      expect(result.shots.single.club, Club.driver);
      final snapshot = await directory.list().first as File;
      expect(await snapshot.readAsString(), isNot(contains('latitude')));
    },
  );

  test('origin only or endpoint only never becomes a measured zero', () async {
    final store = open();
    final round = await store.startRound(18);
    final first = (await store.beginShot(round.id, Club.driver)).pendingShot!;
    await store.recordShotOrigin(round.id, first.id, ShotPoint(0, 0));
    await store.completeShot(round.id, first.id, null);
    final second = (await store.beginShot(round.id, Club.iron7)).pendingShot!;
    final result = await store.completeShot(
      round.id,
      second.id,
      ShotPoint(0, 0),
    );
    expect(result.shots.map((shot) => shot.meters), [null, null]);
  });

  test('an old arrival retry never finishes the next pending shot', () async {
    final store = open();
    final round = await store.startRound(9);
    final first = (await store.beginShot(round.id, Club.iron7)).pendingShot!;
    await store.completeShot(round.id, first.id, null);
    final second = (await store.beginShot(round.id, Club.driver)).pendingShot!;
    final retry = await store.completeShot(round.id, first.id, null);
    expect(retry.pendingShot!.id, second.id);
    expect(retry.shots.single.id, first.id);
  });
}
