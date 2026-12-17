import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaddia/src/round/file_round_repository.dart';

void main() {
  late Directory directory;
  late FileRoundRepository repository;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp(
      'kaddia_repository_test_',
    );
    repository = FileRoundRepository(() async => directory);
  });

  tearDown(() => directory.delete(recursive: true));

  test('fresh local storage has no round', () async {
    expect(await repository.loadActiveRound(), isNull);
  });

  for (final holeCount in [9, 18]) {
    test(
      'a fresh repository restores the same $holeCount-hole round',
      () async {
        final original = await repository.startRound(holeCount);
        final reopened = FileRoundRepository(() async => directory);
        final recovered = (await reopened.loadActiveRound())!;

        expect(original.id, isNotEmpty);
        expect(recovered.id, original.id);
        expect(recovered.holeCount, holeCount);
        expect(recovered.currentHole, 1);
        expect(directory.listSync(), hasLength(1));
      },
    );
  }

  test(
    'restores the saved current hole instead of resetting to the first',
    () async {
      await File.fromUri(directory.uri.resolve('active_round.json'))
          .writeAsString(
            '{"version":1,"id":"fixture-round","holeCount":9,"currentHole":7}',
          );
      final active = (await repository.loadActiveRound())!;
      expect(active.id, 'fixture-round');
      expect(active.holeCount, 9);
      expect(active.currentHole, 7);
      expect((await repository.startRound(18)).id, active.id);
    },
  );

  test('overlapping starts and a later start are idempotent', () async {
    final starts = await Future.wait([
      repository.startRound(9),
      repository.startRound(18),
    ]);
    final reopened = FileRoundRepository(() async => directory);
    final repeated = await reopened.startRound(18);

    expect(starts[0].holeCount, 9);
    expect(starts[1].id, starts[0].id);
    expect(starts[1].holeCount, 9);
    expect(repeated.id, starts[0].id);
    expect(directory.listSync(), hasLength(1));
  });

  test('a corrupt file is not silently overwritten by another start', () async {
    final file = await File.fromUri(directory.uri.resolve('active_round.json'))
        .writeAsString('corrupt');
    await expectLater(repository.loadActiveRound(), throwsFormatException);
    await expectLater(repository.startRound(9), throwsFormatException);
    expect(await file.readAsString(), 'corrupt');
  });

  test('a failed local write does not block a later attempt', () async {
    final blockedPath = await File.fromUri(directory.uri.resolve('blocked'))
        .writeAsString('not a directory');
    var path = Directory(blockedPath.path);
    final retrying = FileRoundRepository(() async => path);

    await expectLater(
      retrying.startRound(9),
      throwsA(isA<FileSystemException>()),
    );
    path = directory;
    expect((await retrying.startRound(9)).holeCount, 9);
  });
}
