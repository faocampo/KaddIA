import 'shot.dart';

/// Current progress in a locally owned golf round.
final class Round {
  Round({
    required this.id,
    required this.holeCount,
    required this.currentHole,
    this.pendingShot,
    Iterable<Shot> shots = const [],
  }) : shots = List.unmodifiable(shots) {
    validateHoleCount(holeCount);
    if (id.isEmpty) throw ArgumentError.value(id, 'id', 'Must not be empty');
    if (currentHole < 1 || currentHole > holeCount) {
      throw RangeError.range(currentHole, 1, holeCount, 'currentHole');
    }
    final ids = <String>{};
    for (final shot in this.shots) {
      if (shot.id.isEmpty ||
          !ids.add(shot.id) ||
          shot.hole < 1 ||
          shot.hole > holeCount ||
          (shot.meters != null &&
              (!shot.meters!.isFinite || shot.meters! < 0))) {
        throw ArgumentError('Golpe inválido');
      }
    }
    final pending = pendingShot;
    if (pending != null &&
        (pending.id.isEmpty ||
            ids.contains(pending.id) ||
            pending.hole != currentHole)) {
      throw ArgumentError('Golpe pendiente inválido');
    }
  }

  final String id;
  final int holeCount;
  final int currentHole;
  final PendingShot? pendingShot;
  final List<Shot> shots;

  Round withShots(Iterable<Shot> shots, PendingShot? pending) => Round(
    id: id,
    holeCount: holeCount,
    currentHole: currentHole,
    pendingShot: pending,
    shots: shots,
  );

  static void validateHoleCount(int holeCount) {
    if (holeCount != 9 && holeCount != 18) {
      throw ArgumentError.value(holeCount, 'holeCount', 'Expected 9 or 18');
    }
  }
}
