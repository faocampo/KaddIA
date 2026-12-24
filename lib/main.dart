import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'src/location/shot_location.dart';
import 'src/round/file_round_repository.dart';
import 'src/round/round_repository.dart';
import 'src/ui/round_screen.dart';
import 'src/ui/kaddia_theme.dart';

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
      debugShowCheckedModeBanner: false,
      theme: kaddiaTheme(),
      home: RoundScreen(repository: repository, locateShot: locateShot),
    );
  }
}
