import 'package:material_ui/material_ui.dart';

import '../round/round.dart';
import '../round/shot.dart';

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
        const SizedBox(height: 8),
        Text(
          'Golpes totales: ${round.totalScore}',
          style: textTheme.titleLarge,
        ),
        const Text('El total incluye los putts.'),
        const SizedBox(height: 8),
        for (var hole = 1; hole <= round.holeCount; hole++)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Hoyo $hole'),
            subtitle: Text(
              !round.isPlayableHole(hole)
                  ? 'Por jugar'
                  : '${round.puttsFor(hole)} putts · ${round.isHoleClosed(hole) ? 'Cerrado' : 'En juego'}',
            ),
            trailing: round.isPlayableHole(hole)
                ? Text('${round.scoreFor(hole)} golpes')
                : null,
            onTap: round.isPlayableHole(hole) ? () => reviewHole(hole) : null,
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
              title: Text(club.label),
              subtitle: Text(
                distances.map((meters) => '${meters.round()} m').join(' · '),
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
    return Card(
      child: ListTile(
        title: Text('Putts: $count'),
        trailing: Row(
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
      ),
    );
  }
}
