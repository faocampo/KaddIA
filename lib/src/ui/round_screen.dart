import 'package:material_ui/material_ui.dart';

import '../location/shot_location.dart';
import '../round/round.dart';
import '../round/round_repository.dart';
import '../round/shot.dart';
import 'scorecard.dart';

class RoundScreen extends StatefulWidget {
  const RoundScreen({
    super.key,
    required this.repository,
    required this.locateShot,
  });

  final RoundRepository repository;
  final LocateShot locateShot;

  @override
  State<RoundScreen> createState() => _RoundScreenState();
}

class _RoundScreenState extends State<RoundScreen> {
  Round? _round;
  bool _busy = true;
  bool _restored = false;
  bool _error = false;
  Club? _club;
  bool _useGps = true;
  bool _showCard = false;
  int? _reviewHole;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    try {
      final round = await widget.repository.loadActiveRound();
      if (!mounted) return;
      setState(() {
        _round = round;
        _restored = round != null;
        _busy = false;
        _error = false;
      });
    } on Exception {
      _showRecovery();
    }
  }

  Future<void> _start(int holeCount) async {
    if (_busy || _error || _round != null) return;
    setState(() => _busy = true);
    try {
      final round = await widget.repository.startRound(holeCount);
      if (!mounted) return;
      setState(() {
        _round = round;
        _restored = false;
        _busy = false;
      });
    } on Exception {
      _showRecovery();
    }
  }

  Future<ShotPoint?> _locate() async {
    if (!_useGps) return null;
    try {
      return await widget.locateShot();
    } on Exception {
      // Unavailable GPS or permission is never a storage failure.
      return null;
    }
  }

  Future<void> _beginShot() async {
    final round = _round;
    final club = _club;
    if (_busy ||
        round == null ||
        round.finished ||
        club == null ||
        round.pendingShot != null) {
      return;
    }
    await _save((repo) async {
      final started = await repo.beginShot(round.id, club);
      final pending = started.pendingShot!;
      final origin = await _locate();
      if (origin == null) return started;
      return repo.recordShotOrigin(round.id, pending.id, origin);
    });
  }

  Future<void> _arrive() async {
    final round = _round;
    final pending = round?.pendingShot;
    if (_busy || round == null || pending == null) return;
    await _save((repo) async {
      final end = pending.origin == null ? null : await _locate();
      return repo.completeShot(round.id, pending.id, end);
    });
  }

  Future<void> _save(Future<Round> Function(RoundRepository) operation) async {
    if (_busy || _error) return;
    setState(() => _busy = true);
    try {
      final next = await operation(widget.repository);
      if (!mounted) return;
      setState(() {
        _round = next;
        _busy = false;
      });
    } on Exception {
      _showRecovery();
    }
  }

  void _setPutts(Round round, int hole, int count) =>
      _save((repo) => repo.setPutts(round.id, hole, count));

  void _closeHole(Round round) =>
      _save((repo) => repo.closeHole(round.id, round.currentHole));

  Future<void> _changeClub(Round round, Shot shot) async {
    final selected = await showDialog<Club>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Cambiar palo'),
        children: [
          for (final club in Club.values)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, club),
              child: Text(club.label),
            ),
        ],
      ),
    );
    if (!mounted || selected == null) return;
    await _save((repo) => repo.correctShot(round.id, shot.id, selected));
  }

  Future<void> _deleteShot(Round round, Shot shot) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar este golpe?'),
        content: Text('Se quitará ${shot.club.label} del hoyo ${shot.hole}.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _save((repo) => repo.correctShot(round.id, shot.id, null));
  }

  void _backFromCard() {
    setState(() {
      if (_reviewHole != null) {
        _reviewHole = null;
      } else {
        _showCard = false;
      }
    });
  }

  void _showRecovery() {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = true;
    });
  }

  void _retry() {
    setState(() {
      _error = false;
      _busy = true;
    });
    _restore();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final active = _round;
    final pending = active?.pendingShot;
    final currentShots = active?.shotsFor(active.currentHole).toList() ?? [];
    final reviewing = _reviewHole;
    return Scaffold(
      appBar: AppBar(
        title: const Text('KaddIA'),
        leading: reviewing != null || (_showCard && active?.finished != true)
            ? IconButton(
                tooltip: 'Volver',
                onPressed: _busy ? null : _backFromCard,
                icon: const Icon(Icons.arrow_back),
              )
            : null,
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                if (_busy)
                  const Row(
                    children: [
                      SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 12),
                      Flexible(child: Text('Cargando vuelta…')),
                    ],
                  )
                else if (_error) ...[
                  Semantics(
                    header: true,
                    child: Text(
                      'No pudimos abrir la vuelta',
                      style: textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Volvé a intentar. No se reemplazó ningún registro.',
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _retry,
                    child: const Text('Reintentar'),
                  ),
                ] else if (active != null && reviewing != null) ...[
                  Text(
                    'Revisar hoyo $reviewing',
                    style: textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Golpes totales del hoyo: ${active.scoreFor(reviewing)}',
                  ),
                  PuttCounter(
                    count: active.puttsFor(reviewing),
                    onChanged: (count) => _setPutts(active, reviewing, count),
                  ),
                  const SizedBox(height: 8),
                  for (final shot in active.shotsFor(reviewing))
                    ListTile(
                      title: Text(shot.club.label),
                      subtitle: Text(
                        shot.meters == null
                            ? 'Sin distancia'
                            : '${shot.meters!.round()} m aprox.',
                      ),
                      onTap: () => _changeClub(active, shot),
                      trailing: IconButton(
                        tooltip: 'Eliminar golpe',
                        onPressed: () => _deleteShot(active, shot),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ),
                  const Text('Tocá un golpe para corregir el palo.'),
                ] else if (active != null && (active.finished || _showCard))
                  Scorecard(
                    round: active,
                    reviewHole: (hole) => setState(() => _reviewHole = hole),
                  )
                else if (active != null) ...[
                  Semantics(
                    header: true,
                    child: Text(
                      _restored ? 'Vuelta recuperada' : 'Vuelta iniciada',
                      style: textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Hoyo ${active.currentHole} de ${active.holeCount}',
                    style: textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Guardada en este teléfono. No necesitás conexión.',
                  ),
                  const SizedBox(height: 20),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Usar GPS para medir'),
                    subtitle: const Text(
                      'El golpe se guarda igual sin ubicación.',
                    ),
                    value: _useGps,
                    onChanged: (value) => setState(() => _useGps = value),
                  ),
                  if (pending case final shot?) ...[
                    Text('Golpe pendiente · ${shot.club.label}'),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: _arrive,
                      child: const Text('Llegué a la pelota'),
                    ),
                  ] else ...[
                    const SizedBox(height: 8),
                    DropdownButton<Club>(
                      isExpanded: true,
                      hint: const Text('Elegí un palo'),
                      value: _club,
                      onChanged: (club) => setState(() => _club = club),
                      items: [
                        for (final club in Club.values)
                          DropdownMenuItem(
                            value: club,
                            child: Text(club.label),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _club == null ? null : _beginShot,
                      child: const Text('Ya pegué'),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Text('Golpes del hoyo: ${currentShots.length}'),
                  if (currentShots.lastOrNull case final shot?)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(shot.club.label),
                      trailing: Text(
                        shot.meters == null
                            ? 'Sin distancia'
                            : '${shot.meters!.round()} m aprox.',
                      ),
                    ),
                  PuttCounter(
                    count: active.puttsFor(active.currentHole),
                    onChanged: (count) =>
                        _setPutts(active, active.currentHole, count),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed:
                        pending == null &&
                            active.scoreFor(active.currentHole) > 0
                        ? () => _closeHole(active)
                        : null,
                    child: Text(
                      active.currentHole == active.holeCount
                          ? 'Terminar vuelta'
                          : 'Cerrar hoyo',
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _showCard = true),
                    child: const Text('Ver tarjeta'),
                  ),
                ] else ...[
                  Semantics(
                    header: true,
                    child: Text(
                      'Empezar una vuelta',
                      style: textTheme.headlineMedium,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Elegí cuántos hoyos vas a jugar. Funciona sin conexión.',
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => _start(9),
                    child: const Text('Jugar 9 hoyos'),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => _start(18),
                    child: const Text('Jugar 18 hoyos'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
