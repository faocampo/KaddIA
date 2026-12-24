import 'shot.dart';

/// Current progress in a locally owned golf round.
final class Round {
  Round({
    required this.id,
    required this.holeCount,
    required this.currentHole,
    this.pendingShot,
    this.finished = false,
    Map<int, int> putts = const {},
    Iterable<Shot> shots = const [],
  }) : shots = List.unmodifiable(shots),
       putts = Map.unmodifiable(putts) {
    validateHoleCount(holeCount);
    if (id.isEmpty) throw ArgumentError.value(id, 'id', 'Must not be empty');
    if (currentHole < 1 || currentHole > holeCount) {
      throw RangeError.range(currentHole, 1, holeCount, 'currentHole');
    }
    if (finished && currentHole != holeCount) {
      throw ArgumentError('Vuelta terminada antes del último hoyo');
    }
    if (this.putts.entries.any(
      (entry) =>
          !isPlayableHole(entry.key) ||
          entry.value < 0 ||
          entry.value > maxPutts,
    )) {
      throw ArgumentError('Cantidad de putts inválida');
    }
    final ids = <String>{};
    for (final shot in this.shots) {
      if (shot.id.isEmpty ||
          !ids.add(shot.id) ||
          !isPlayableHole(shot.hole) ||
          (shot.meters != null &&
              (!shot.meters!.isFinite || shot.meters! < 0))) {
        throw ArgumentError('Golpe inválido');
      }
    }
    final pending = pendingShot;
    if (pending != null &&
        (pending.id.isEmpty ||
            ids.contains(pending.id) ||
            pending.hole != currentHole ||
            finished)) {
      throw ArgumentError('Golpe pendiente inválido');
    }
  }

  final String id;
  final int holeCount;
  final int currentHole;
  final PendingShot? pendingShot;
  final List<Shot> shots;
  final Map<int, int> putts;
  final bool finished;

  static const maxPutts = 99;

  bool isPlayableHole(int hole) => hole >= 1 && hole <= currentHole;
  bool isHoleClosed(int hole) =>
      isPlayableHole(hole) && (finished || hole < currentHole);

  int puttsFor(int hole) => putts[hole] ?? 0;

  Iterable<Shot> shotsFor(int hole) => shots.where((shot) => shot.hole == hole);

  int scoreFor(int hole) => shotsFor(hole).length + puttsFor(hole);

  int get totalScore => shots.length + putts.values.fold(0, (a, b) => a + b);

  Map<Club, List<double>> get distancesByClub {
    final distances = <Club, List<double>>{};
    for (final shot in shots) {
      if (shot.meters case final distance?) {
        (distances[shot.club] ??= []).add(distance);
      }
    }
    return distances;
  }

  Round withShots(Iterable<Shot> shots, PendingShot? pending) => Round(
    id: id,
    holeCount: holeCount,
    currentHole: currentHole,
    pendingShot: pending,
    shots: shots,
    putts: putts,
    finished: finished,
  );

  Round withScore({int? currentHole, Map<int, int>? putts, bool? finished}) =>
      Round(
        id: id,
        holeCount: holeCount,
        currentHole: currentHole ?? this.currentHole,
        pendingShot: pendingShot,
        shots: shots,
        putts: putts ?? this.putts,
        finished: finished ?? this.finished,
      );

  static void validateHoleCount(int holeCount) {
    if (holeCount != 9 && holeCount != 18) {
      throw ArgumentError.value(holeCount, 'holeCount', 'Expected 9 or 18');
    }
  }
}
