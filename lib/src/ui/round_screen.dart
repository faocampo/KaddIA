import 'package:material_ui/material_ui.dart';

import '../round/round.dart';
import '../round/round_repository.dart';

class RoundScreen extends StatefulWidget {
  const RoundScreen({super.key, required this.repository});

  final RoundRepository repository;

  @override
  State<RoundScreen> createState() => _RoundScreenState();
}

class _RoundScreenState extends State<RoundScreen> {
  Round? _round;
  bool _busy = true;
  bool _restored = false;
  bool _error = false;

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
    return Scaffold(
      appBar: AppBar(title: const Text('KaddIA')),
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
                ] else if (active != null) ...[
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
