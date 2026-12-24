import 'package:material_ui/material_ui.dart';

import 'kaddia_theme.dart';

/// Resolution-independent decorative course-inspired art. This is not
/// geographical information, a measured trajectory or a map.
class GolfLandscape extends StatelessWidget {
  const GolfLandscape({super.key, this.dark = false, this.height = 80});
  final bool dark;
  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _LandscapePainter(dark: dark)),
    ),
  );
}

class _LandscapePainter extends CustomPainter {
  const _LandscapePainter({required this.dark});
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 360, size.height / 88);
    final back = Path()
      ..moveTo(0, 61)
      ..cubicTo(72, 48, 110, 68, 176, 31)
      ..cubicTo(250, -9, 306, 12, 360, 23)
      ..lineTo(360, 88)
      ..lineTo(0, 88)
      ..close();
    canvas.drawPath(back, Paint()..color = KaddiaColors.sand);
    final mid = Path()
      ..moveTo(0, 70)
      ..cubicTo(80, 23, 138, 78, 219, 46)
      ..cubicTo(286, 21, 321, 39, 360, 55)
      ..lineTo(360, 88)
      ..lineTo(0, 88)
      ..close();
    canvas.drawPath(
      mid,
      Paint()..color = dark ? KaddiaColors.petroleum : KaddiaColors.sage,
    );
    final front = Path()
      ..moveTo(0, 78)
      ..cubicTo(90, 51, 145, 100, 228, 64)
      ..cubicTo(277, 42, 329, 72, 360, 70)
      ..lineTo(360, 88)
      ..lineTo(0, 88)
      ..close();
    canvas.drawPath(front, Paint()..color = KaddiaColors.terracotta);
    final contour = Paint()
      ..color = KaddiaColors.cream
      ..strokeWidth = .8
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 5; i++) {
      final y = i * 5.0;
      canvas.drawPath(
        Path()
          ..moveTo(0, 79 + y)
          ..cubicTo(90, 49 + y, 145, 100 + y, 228, 64 + y)
          ..cubicTo(277, 42 + y, 329, 72 + y, 360, 70 + y),
        contour,
      );
    }
    final flag = Paint()..color = KaddiaColors.pine;
    canvas.drawRect(const Rect.fromLTWH(281, 5, 2, 37), flag);
    canvas.drawPath(
      Path()
        ..moveTo(283, 5)
        ..lineTo(303, 12)
        ..lineTo(283, 20)
        ..close(),
      flag,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LandscapePainter oldDelegate) =>
      dark != oldDelegate.dark;
}

/// A small, reusable vector illustration for club selection and history.
/// Decorative: the adjacent label is the source of club identity.
class ClubGlyph extends StatelessWidget {
  const ClubGlyph({super.key, required this.woodLike});
  final bool woodLike;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: 42,
      child: CustomPaint(painter: _ClubPainter(woodLike)),
    ),
  );
}

class _ClubPainter extends CustomPainter {
  const _ClubPainter(this.woodLike);
  final bool woodLike;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 42, size.height / 42);
    final ink = Paint()
      ..color = KaddiaColors.pine
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(26, 24), const Offset(37, 3), ink);
    final head = woodLike
        ? (Path()
            ..moveTo(27, 23)
            ..cubicTo(18, 18, 5, 20, 4, 29)
            ..cubicTo(4, 39, 23, 39, 27, 23)
            ..close())
        : (Path()
            ..moveTo(27, 24)
            ..lineTo(22, 35)
            ..quadraticBezierTo(18, 40, 5, 37)
            ..quadraticBezierTo(1, 36, 4, 30)
            ..lineTo(8, 23)
            ..quadraticBezierTo(13, 20, 27, 24)
            ..close());
    canvas.drawPath(head, Paint()..color = KaddiaColors.sand);
    canvas.drawPath(head, ink);
    if (!woodLike) {
      for (var y = 27.0; y < 36; y += 2.6) {
        canvas.drawLine(Offset(8, y), Offset(19, y), ink..strokeWidth = .6);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ClubPainter oldDelegate) =>
      oldDelegate.woodLike != woodLike;
}
