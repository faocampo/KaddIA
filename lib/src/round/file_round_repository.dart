import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'round.dart';
import 'round_repository.dart';

/// One instance owns writes from this app process. Each start is serialized,
/// including the existence check, so a rapid duplicate request is idempotent.
final class FileRoundRepository implements RoundRepository {
  FileRoundRepository(this._getDirectory);

  final Future<Directory> Function() _getDirectory;
  static const _fileName = 'active_round.json';
  Future<void> _pendingWrites = Future<void>.value();

  Future<File> _activeFile() async =>
      File.fromUri((await _getDirectory()).uri.resolve(_fileName));

  @override
  Future<Round?> loadActiveRound() async {
    await _pendingWrites;
    return _read(await _activeFile());
  }

  @override
  Future<Round> startRound(int holeCount) {
    Round.validateHoleCount(holeCount);
    final result = _pendingWrites.then((_) => _start(holeCount));
    // An individual failure reaches its caller, not later queued operations.
    _pendingWrites = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return result;
  }

  Future<Round> _start(int holeCount) async {
    final target = await _activeFile();
    final existing = await _read(target);
    if (existing != null) return existing;

    final random = Random.secure();
    final id = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final round = Round(id: id, holeCount: holeCount, currentHole: 1);

    await target.parent.create(recursive: true);
    final temporary = File('${target.path}.$id.tmp');
    try {
      await temporary.writeAsString(
        jsonEncode({
          'version': 1,
          'id': round.id,
          'holeCount': round.holeCount,
          'currentHole': round.currentHole,
        }),
        flush: true,
      );
      // The app does not expose an active round until durable local write
      // succeeds. A relaunch only reads the atomically replaced final file.
      await temporary.rename(target.path);
    } on FileSystemException {
      try {
        if (await temporary.exists()) await temporary.delete();
      } on FileSystemException {
        // Preserve the original error; a temporary file is never used to load.
      }
      rethrow;
    }
    return round;
  }

  Future<Round?> _read(File file) async {
    if (!await file.exists()) return null;
    final json = jsonDecode(await file.readAsString());
    if (json is! Map<String, dynamic> ||
        json['version'] != 1 ||
        json['id'] is! String ||
        json['holeCount'] is! int ||
        json['currentHole'] is! int) {
      throw const FormatException('Formato de vuelta no reconocido.');
    }

    try {
      return Round(
        id: json['id'] as String,
        holeCount: json['holeCount'] as int,
        currentHole: json['currentHole'] as int,
      );
    } on ArgumentError {
      throw const FormatException(
        'La vuelta guardada contiene datos inválidos.',
      );
    }
  }
}
