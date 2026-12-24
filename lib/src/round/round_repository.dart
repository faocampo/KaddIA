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

  /// Sets an absolute separate count; replay never adds putts twice.
  Future<Round> setPutts(String roundId, int hole, int count);

  /// Closes the named hole at most once, advancing or finishing the card.
  Future<Round> closeHole(String roundId, int hole);

  /// Changes the recorded club or removes the shot without changing putts.
  Future<Round> correctShot(String roundId, String shotId, Club? club);
}
