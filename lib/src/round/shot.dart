import 'dart:math';

enum Club {
  driver('Driver'),
  wood3('Madera 3'),
  wood5('Madera 5'),
  hybrid3('Híbrido 3'),
  hybrid4('Híbrido 4'),
  hybrid5('Híbrido 5'),
  iron3('Hierro 3'),
  iron4('Hierro 4'),
  iron5('Hierro 5'),
  iron6('Hierro 6'),
  iron7('Hierro 7'),
  iron8('Hierro 8'),
  iron9('Hierro 9'),
  pitchingWedge('Pitching wedge'),
  gapWedge('Gap wedge'),
  sandWedge('Sand wedge'),
  lobWedge('Lob wedge'),
  other('Otro palo');

  const Club(this.label);
  final String label;
}

final class ShotPoint {
  ShotPoint(this.latitude, this.longitude) {
    if (!latitude.isFinite ||
        latitude.abs() > 90 ||
        !longitude.isFinite ||
        longitude.abs() > 180) {
      throw ArgumentError('Coordenadas inválidas');
    }
  }

  final double latitude;
  final double longitude;

  double metersTo(ShotPoint end) {
    const toRadians = pi / 180;
    final deltaLat = (end.latitude - latitude) * toRadians;
    final deltaLon = (end.longitude - longitude) * toRadians;
    final a =
        pow(sin(deltaLat / 2), 2) +
        cos(latitude * toRadians) *
            cos(end.latitude * toRadians) *
            pow(sin(deltaLon / 2), 2);
    return 2 * 6371000 * asin(sqrt(a.clamp(0.0, 1.0)));
  }
}

final class PendingShot {
  const PendingShot({
    required this.id,
    required this.hole,
    required this.club,
    this.origin,
  });
  final String id;
  final int hole;
  final Club club;
  final ShotPoint? origin;
}

final class Shot {
  const Shot({
    required this.id,
    required this.hole,
    required this.club,
    required this.meters,
  });
  final String id;
  final int hole;
  final Club club;
  final double? meters;
}
