import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'round.dart';
import 'round_repository.dart';
import 'shot.dart';

/// One instance owns writes from this app process. Each write reads the latest
/// snapshot; one atomic rename persists both sides of every transition.
final class FileRoundRepository implements RoundRepository {
  FileRoundRepository(this._getDirectory);

  final Future<Directory> Function() _getDirectory;
  static const _fileName = 'active_round.json';
  Future<void> _pendingWrites = Future<void>.value();

  Future<File> _activeFile() async =>
      File.fromUri((await _getDirectory()).uri.resolve(_fileName));

  @override
  Future<Round?> loadActiveRound() async {
    await _pendingWrites;
    return _read(await _activeFile());
  }

  Future<Round> _serialize(Future<Round> Function() operation) {
    final result = _pendingWrites.then((_) => operation());
    _pendingWrites = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return result;
  }

  @override
  Future<Round> startRound(int holeCount) {
    Round.validateHoleCount(holeCount);
    return _serialize(() async {
      final target = await _activeFile();
      final existing = await _read(target);
      if (existing != null) return existing;
      final round = Round(id: _newId(), holeCount: holeCount, currentHole: 1);
      await _write(target, round);
      return round;
    });
  }

  Future<Round> _modify(String roundId, Round Function(Round) update) =>
      _serialize(() async {
        final target = await _activeFile();
        final round = await _read(target);
        if (round == null || round.id != roundId) {
          throw const FormatException('La vuelta activa cambió.');
        }
        final next = update(round);
        if (!identical(next, round)) await _write(target, next);
        return next;
      });

  @override
  Future<Round> beginShot(String roundId, Club club) =>
      _modify(roundId, (round) {
        if (round.finished) {
          throw const FormatException('La vuelta ya está terminada.');
        }
        if (round.pendingShot != null) return round;
        return round.withShots(
          round.shots,
          PendingShot(id: _newId(), hole: round.currentHole, club: club),
        );
      });

  @override
  Future<Round> recordShotOrigin(
    String roundId,
    String shotId,
    ShotPoint origin,
  ) => _modify(roundId, (round) {
    final pending = round.pendingShot;
    if (pending == null || pending.id != shotId || pending.origin != null) {
      return round;
    }
    return round.withShots(
      round.shots,
      PendingShot(
        id: pending.id,
        hole: pending.hole,
        club: pending.club,
        origin: origin,
      ),
    );
  });

  @override
  Future<Round> completeShot(String roundId, String shotId, ShotPoint? end) =>
      _modify(roundId, (round) {
        if (round.shots.any((shot) => shot.id == shotId)) return round;
        final pending = round.pendingShot;
        if (pending == null || pending.id != shotId) {
          throw const FormatException(
            'No hay un golpe pendiente para guardar.',
          );
        }
        return round.withShots([
          ...round.shots,
          Shot(
            id: pending.id,
            hole: pending.hole,
            club: pending.club,
            meters: end == null ? null : pending.origin?.metersTo(end),
          ),
        ], null);
      });

  @override
  Future<Round> setPutts(String roundId, int hole, int count) => _modify(
    roundId,
    (round) {
      if (!round.isPlayableHole(hole) || count < 0 || count > Round.maxPutts) {
        throw const FormatException('Cantidad de putts inválida.');
      }
      if (round.puttsFor(hole) == count) return round;
      final counts = {...round.putts};
      if (count == 0) {
        counts.remove(hole);
      } else {
        counts[hole] = count;
      }
      return round.withScore(putts: counts);
    },
  );

  @override
  Future<Round> closeHole(String roundId, int hole) =>
      _modify(roundId, (round) {
        if (!round.isPlayableHole(hole)) {
          throw const FormatException('Sólo podés cerrar el hoyo en juego.');
        }
        if (round.isHoleClosed(hole)) return round;
        if (round.pendingShot != null || round.scoreFor(hole) == 0) {
          throw const FormatException(
            'Terminá de registrar el hoyo antes de cerrarlo.',
          );
        }
        return hole == round.holeCount
            ? round.withScore(finished: true)
            : round.withScore(currentHole: hole + 1);
      });

  @override
  Future<Round> correctShot(String roundId, String shotId, Club? club) =>
      _modify(roundId, (round) {
        final index = round.shots.indexWhere((shot) => shot.id == shotId);
        if (index == -1) return round;
        final current = round.shots[index];
        if (current.club == club) return round;
        final shots = [...round.shots];
        if (club == null) {
          shots.removeAt(index);
        } else {
          shots[index] = Shot(
            id: current.id,
            hole: current.hole,
            club: club,
            meters: current.meters,
          );
        }
        return round.withShots(shots, round.pendingShot);
      });

  String _newId() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  Future<void> _write(File target, Round round) async {
    await target.parent.create(recursive: true);
    final temporary = File('${target.path}.${_newId()}.tmp');
    final pending = round.pendingShot;
    try {
      await temporary.writeAsString(
        jsonEncode({
          'version': 3,
          'finished': round.finished,
          'putts': round.putts.map(
            (hole, count) => MapEntry(hole.toString(), count),
          ),
          'id': round.id,
          'holeCount': round.holeCount,
          'currentHole': round.currentHole,
          'shots': [
            for (final shot in round.shots)
              {
                'id': shot.id,
                'hole': shot.hole,
                'club': shot.club.name,
                'meters': shot.meters,
              },
          ],
          'pendingShot': pending == null
              ? null
              : {
                  'id': pending.id,
                  'hole': pending.hole,
                  'club': pending.club.name,
                  if (pending.origin case final origin?)
                    'origin': {
                      'latitude': origin.latitude,
                      'longitude': origin.longitude,
                    },
                },
        }),
        flush: true,
      );
      await temporary.rename(target.path);
    } on FileSystemException {
      try {
        if (await temporary.exists()) await temporary.delete();
      } on FileSystemException {
        // Preserve the original error; temporary files are never read.
      }
      rethrow;
    }
  }

  Future<Round?> _read(File file) async {
    if (!await file.exists()) return null;
    final json = jsonDecode(await file.readAsString());
    if (json is! Map<String, dynamic> ||
        (!const {1, 2, 3}.contains(json['version']))) {
      throw const FormatException('Formato de vuelta no reconocido.');
    }
    try {
      final version = json['version'];
      final pending = version != 1
          ? json['pendingShot'] as Map<String, dynamic>?
          : null;
      final origin = pending?['origin'] as Map<String, dynamic>?;
      return Round(
        id: json['id'] as String,
        holeCount: json['holeCount'] as int,
        currentHole: json['currentHole'] as int,
        finished: version == 3 ? json['finished'] as bool : false,
        putts: version == 3
            ? (json['putts'] as Map<String, dynamic>).map(
                (hole, count) => MapEntry(int.parse(hole), count as int),
              )
            : const {},
        shots: version == 1
            ? const []
            : [
                for (final raw in json['shots'] as List<dynamic>)
                  _decodeShot(raw as Map<String, dynamic>),
              ],
        pendingShot: pending == null
            ? null
            : PendingShot(
                id: pending['id'] as String,
                hole: pending['hole'] as int,
                club: Club.values.byName(pending['club'] as String),
                origin: origin == null
                    ? null
                    : ShotPoint(
                        (origin['latitude'] as num).toDouble(),
                        (origin['longitude'] as num).toDouble(),
                      ),
              ),
      );
    } on ArgumentError {
      throw const FormatException(
        'La vuelta guardada contiene datos inválidos.',
      );
    } on TypeError {
      throw const FormatException(
        'La vuelta guardada contiene datos inválidos.',
      );
    }
  }

  Shot _decodeShot(Map<String, dynamic> raw) => Shot(
    id: raw['id'] as String,
    hole: raw['hole'] as int,
    club: Club.values.byName(raw['club'] as String),
    meters: (raw['meters'] as num?)?.toDouble(),
  );
}
