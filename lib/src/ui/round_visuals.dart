import 'package:material_ui/material_ui.dart';

import '../round/round.dart';
import '../round/shot.dart';
import 'kaddia_theme.dart';
import 'landscape.dart';

class HoleHero extends StatelessWidget {
  const HoleHero({
    super.key,
    required this.round,
    this.latest,
    this.confirmed = false,
  });

  final Round round;
  final Shot? latest;
  final bool confirmed;

  @override
  Widget build(BuildContext context) {
    final shot = latest;
    final content = shot == null ? _hole(context) : _measurement(context, shot);
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      child: KeyedSubtree(
        key: ValueKey(shot?.id ?? 'hole-${round.currentHole}'),
        child: content,
      ),
    );
  }

  Widget _hole(BuildContext context) => Container(
    decoration: BoxDecoration(
      border: Border.all(color: KaddiaColors.line),
      borderRadius: BorderRadius.circular(18),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                round.currentHole.toString().padLeft(2, '0'),
                style: editorial(context, 66),
              ),
              Text('Hoyo en juego', style: editorial(context, 20)),
            ],
          ),
        ),
        const GolfLandscape(height: 56),
      ],
    ),
  );

  Widget _measurement(BuildContext context, Shot shot) => Container(
    decoration: BoxDecoration(
      color: KaddiaColors.petroleum,
      borderRadius: BorderRadius.circular(18),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    confirmed ? Icons.check_circle : Icons.history,
                    color: KaddiaColors.gold,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Semantics(
                      liveRegion: confirmed,
                      child: Text(
                        confirmed ? 'Golpe registrado' : 'Último golpe',
                        style: const TextStyle(
                          color: KaddiaColors.cream,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                shot.meters == null
                    ? 'Sin distancia'
                    : '${(shot.meters! / 0.9144).round()} yd',
                style: editorial(
                  context,
                  shot.meters == null ? 28 : 52,
                  color: KaddiaColors.cream,
                ),
              ),
              if (shot.meters != null)
                const Text(
                  'Distancia estimada',
                  style: TextStyle(color: KaddiaColors.cream, fontSize: 12),
                ),
              Text(
                shot.club.label,
                style: const TextStyle(color: KaddiaColors.cream, fontSize: 18),
              ),
            ],
          ),
        ),
        const GolfLandscape(dark: true, height: 56),
      ],
    ),
  );
}

/// Progress marks are decorative; the preceding text exposes hole and total.
class HoleProgress extends StatelessWidget {
  const HoleProgress({super.key, required this.round});
  final Round round;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (var hole = 1; hole <= round.holeCount; hole++)
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: round.isHoleClosed(hole) ? KaddiaColors.pine : null,
              border: Border.all(
                width: hole == round.currentHole ? 2 : 1,
                color: hole == round.currentHole
                    ? KaddiaColors.terracotta
                    : KaddiaColors.pine,
              ),
            ),
          ),
      ],
    ),
  );
}
