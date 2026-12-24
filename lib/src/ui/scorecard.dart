import 'package:material_ui/material_ui.dart';

import '../round/round.dart';
import '../round/shot.dart';
import 'kaddia_theme.dart';
import 'landscape.dart';

class Scorecard extends StatelessWidget {
  const Scorecard({super.key, required this.round, required this.reviewHole});

  final Round round;
  final ValueChanged<int> reviewHole;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final history = round.distancesByClub;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            round.finished ? 'Tarjeta final' : 'Tarjeta de la vuelta',
            style: textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: round.finished
                ? KaddiaColors.terracotta
                : KaddiaColors.petroleum,
            borderRadius: BorderRadius.circular(18),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      round.finished ? 'Vuelta finalizada' : 'Vuelta en juego',
                      style: const TextStyle(
                        color: KaddiaColors.cream,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Semantics(
                      label: 'Golpes totales: ${round.totalScore}',
                      excludeSemantics: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${round.totalScore}',
                            style: editorial(
                              context,
                              58,
                              color: KaddiaColors.cream,
                            ),
                          ),
                          const Text(
                            'Golpes totales',
                            style: TextStyle(
                              color: KaddiaColors.cream,
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${round.putts.values.fold<int>(0, (total, count) => total + count)} putts · '
                      '${round.finished ? round.holeCount : round.currentHole - 1} de ${round.holeCount} hoyos cerrados',
                      style: const TextStyle(
                        color: KaddiaColors.cream,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Text(
                      'El total incluye los putts.',
                      style: TextStyle(color: KaddiaColors.cream),
                    ),
                  ],
                ),
              ),
              const GolfLandscape(dark: true, height: 52),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text('Tarjeta', style: editorial(context, 24)),
        const Text('Tocá un hoyo para revisar o corregir.'),
        const SizedBox(height: 8),
        // A wrapping scorecard rather than a dense 9/18-column grid:
        // targets remain big enough on small devices and at larger font sizes.
        LayoutBuilder(
          builder: (context, constraints) {
            final columns =
                constraints.maxWidth < 340 ||
                    MediaQuery.textScalerOf(context).scale(14) > 20
                ? 2
                : 3;
            final width = (constraints.maxWidth - (columns - 1) * 8) / columns;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var hole = 1; hole <= round.holeCount; hole++)
                  SizedBox(
                    width: width,
                    child: OutlinedButton(
                      onPressed: round.isPlayableHole(hole)
                          ? () => reviewHole(hole)
                          : null,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 6,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Hoyo $hole'),
                          Text(
                            round.isPlayableHole(hole)
                                ? '${round.scoreFor(hole)} golpes'
                                : 'Por jugar',
                            style: TextStyle(fontWeight: FontWeight.w700),
                            textAlign: TextAlign.center,
                          ),
                          if (round.isPlayableHole(hole))
                            Text(
                              '${round.puttsFor(hole)} putts',
                              style: textTheme.labelSmall,
                              textAlign: TextAlign.center,
                            ),
                          if (hole == round.currentHole && !round.finished)
                            const Text('En juego', textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text('Distancias por palo', style: textTheme.titleLarge),
        ),
        const Text('Esta vuelta. Sólo golpes con distancia medida.'),
        if (history.isEmpty) const Text('Todavía no hay mediciones.'),
        for (final club in Club.values)
          if (history[club] case final distances?)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ClubGlyph(
                woodLike:
                    club == Club.driver ||
                    club == Club.wood3 ||
                    club == Club.wood5,
              ),
              title: Text(club.label, style: textTheme.titleMedium),
              subtitle: Text(
                distances
                    .map((meters) => '${(meters / 0.9144).round()} yd')
                    .join(' · '),
              ),
            ),
      ],
    );
  }
}

class PuttCounter extends StatelessWidget {
  const PuttCounter({super.key, required this.count, required this.onChanged});

  final int count;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: KaddiaColors.line),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              'Putts: $count',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Quitar putt',
                onPressed: count > 0 ? () => onChanged(count - 1) : null,
                icon: const Icon(Icons.remove),
              ),
              IconButton(
                tooltip: 'Sumar putt',
                onPressed: count < Round.maxPutts
                    ? () => onChanged(count + 1)
                    : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
