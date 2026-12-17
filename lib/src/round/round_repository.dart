import 'round.dart';

abstract interface class RoundRepository {
  Future<Round?> loadActiveRound();

  /// Starts a round or returns the existing one, never replacing it.
  Future<Round> startRound(int holeCount);
}
