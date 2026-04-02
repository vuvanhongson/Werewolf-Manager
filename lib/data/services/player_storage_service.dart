import 'dart:io';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import '../../domain/models/player.dart';

class PlayerStorageService {
  final box = Hive.box('players');

  // 🔥 LOAD PLAYERS (bạn đang thiếu cái này)
  List<Player> loadPlayers() {
    final data = box.values.toList();
    return data.map((e) => Player.fromMap(Map.from(e))).toList();
  }

  Future<void> savePlayers(List<Player> players) async {
    await box.clear();
    for (var p in players) {
      await box.add(p.toMap());
    }
  }

  // 🔥 SAVE IMAGE → return filename
  Future<String> saveImageToLocal(String originalPath) async {
    final dir = await getApplicationDocumentsDirectory();

    final fileName =
        "avatar_${DateTime.now().millisecondsSinceEpoch}.png";

    final newPath = "${dir.path}/$fileName";

    await File(originalPath).copy(newPath);

    return fileName;
  }

  // 🔥 BUILD FULL PATH
  Future<String?> getFullPath(String? fileName) async {
    if (fileName == null) return null;

    final dir = await getApplicationDocumentsDirectory();
    return "${dir.path}/$fileName";
  }
}