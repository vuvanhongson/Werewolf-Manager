import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/role.dart';
// import '../../data/role_config.dart';

final gameSetupProvider =
    StateNotifierProvider<GameSetupNotifier, Map<String, int>>(
  (ref) => GameSetupNotifier(),
);

class GameSetupNotifier extends StateNotifier<Map<String, int>> {
  GameSetupNotifier() : super({});

  void increase(Role role) {
    final current = state[role.id] ?? 0;
    if (current >= role.max) return;

    state = {
      ...state,
      role.id: current + 1,
    };
  }

  void decrease(Role role) {
    final current = state[role.id] ?? 0;
    if (current <= 0) return;

    state = {
      ...state,
      role.id: current - 1,
    };
  }

  int getTotal() {
    return state.values.fold(0, (a, b) => a + b);
  }

  bool validate(int playerCount) {
    final total = getTotal();

    final wolfCount = state['wolf'] ?? 0;

    return total == playerCount && wolfCount > 0;
  }
}