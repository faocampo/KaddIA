import 'package:geolocator/geolocator.dart';

import '../round/shot.dart';

typedef LocateShot = Future<ShotPoint?> Function();

/// Foreground, on demand only. Ignore stale or too imprecise fixes.
final class ShotLocation {
  bool _askedForPermission = false;

  Future<ShotPoint?> locate() async {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied && !_askedForPermission) {
      _askedForPermission = true;
      permission = await Geolocator.requestPermission();
    }
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      return null;
    }
    final fix = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 5),
      ),
    );
    if (!fix.accuracy.isFinite ||
        fix.accuracy <= 0 ||
        fix.accuracy > 25 ||
        DateTime.now().difference(fix.timestamp).abs() >
            const Duration(seconds: 20)) {
      return null;
    }
    try {
      return ShotPoint(fix.latitude, fix.longitude);
    } on ArgumentError {
      return null;
    }
  }
}

Future<ShotPoint?> noShotLocation() async => null;
