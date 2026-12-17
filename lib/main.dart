import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'src/location/shot_location.dart';
import 'src/round/file_round_repository.dart';
import 'src/round/round_repository.dart';
import 'src/ui/round_screen.dart';

void main() {
  runApp(
    KaddiaApp(
      repository: FileRoundRepository(getApplicationSupportDirectory),
      locateShot: ShotLocation().locate,
    ),
  );
}

class KaddiaApp extends StatelessWidget {
  const KaddiaApp({
    super.key,
    required this.repository,
    this.locateShot = noShotLocation,
  });

  final RoundRepository repository;
  final LocateShot locateShot;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KaddIA',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1C513D)),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
        ),
      ),
      home: RoundScreen(repository: repository, locateShot: locateShot),
    );
  }
}
