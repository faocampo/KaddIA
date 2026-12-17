/// Current progress in a locally owned golf round.
final class Round {
  Round({
    required this.id,
    required this.holeCount,
    required this.currentHole,
  }) {
    validateHoleCount(holeCount);
    if (id.isEmpty) throw ArgumentError.value(id, 'id', 'Must not be empty');
    if (currentHole < 1 || currentHole > holeCount) {
      throw RangeError.range(currentHole, 1, holeCount, 'currentHole');
    }
  }

  final String id;
  final int holeCount;
  final int currentHole;

  static void validateHoleCount(int holeCount) {
    if (holeCount != 9 && holeCount != 18) {
      throw ArgumentError.value(holeCount, 'holeCount', 'Expected 9 or 18');
    }
  }
}
