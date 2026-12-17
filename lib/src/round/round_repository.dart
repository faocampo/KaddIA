import 'round.dart';
import 'shot.dart';

abstract interface class RoundRepository {
  Future<Round?> loadActiveRound();

  /// Starts a round or returns the existing one, never replacing it.
  Future<Round> startRound(int holeCount);

  /// Persists the pending record before the UI waits for optional GPS.
  Future<Round> beginShot(String roundId, Club club);

  /// Records a fix only if this exact shot is still pending.
  Future<Round> recordShotOrigin(
    String roundId,
    String shotId,
    ShotPoint origin,
  );

  /// Commits a shot at most once, including after a process restart.
  Future<Round> completeShot(String roundId, String shotId, ShotPoint? end);
}
