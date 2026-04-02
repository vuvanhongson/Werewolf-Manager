import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/models/player.dart';
import '../../data/services/player_storage_service.dart';

final playerProvider =
    StateNotifierProvider<PlayerNotifier, List<Player>>(
  (ref) => PlayerNotifier(),
);

class PlayerNotifier extends StateNotifier<List<Player>> {
  PlayerNotifier() : super([]) {
    load();
  }

  final _service = PlayerStorageService();
  final _uuid = const Uuid();

  void load() {
    state = _service.loadPlayers();
  }

  Future<void> addPlayer(String name, String? avatarPath) async {
    String? fileName;

    if (avatarPath != null) {
      fileName = await _service.saveImageToLocal(avatarPath);
    }

    state = [
      ...state,
      Player(
        id: _uuid.v4(),
        name: name,
        avatarFileName: fileName,
      )
    ];

    await _service.savePlayers(state);
  }

  Future<void> updatePlayer(Player player, String? newAvatarPath) async {
    String? fileName = player.avatarFileName;

    if (newAvatarPath != null) {
      fileName = await _service.saveImageToLocal(newAvatarPath);
    }

    state = [
      for (final p in state)
        if (p.id == player.id)
          player.copyWith(avatarFileName: fileName)
        else
          p
    ];

    await _service.savePlayers(state);
  }

  Future<void> removePlayer(String id) async {
    state = state.where((e) => e.id != id).toList();
    await _service.savePlayers(state);
  }
}