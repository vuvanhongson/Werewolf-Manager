import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final assignRoleProvider =
    StateNotifierProvider<AssignRoleNotifier, Map<String, String>>(
  (ref) => AssignRoleNotifier(),
);

class AssignRoleNotifier extends StateNotifier<Map<String, String>> {
  AssignRoleNotifier() : super({});

  void assign(String playerId, String roleId) {
    final oldRole = state[playerId];

    final newState = Map<String, String>.from(state);

    if (oldRole != null) {
      newState.remove(playerId);
    }

    newState[playerId] = roleId;

    state = newState;
  }

  void unassign(String playerId) {
    final newState = Map<String, String>.from(state);
    newState.remove(playerId);
    state = newState;
  }

  int countRole(String roleId) {
    return state.values.where((e) => e == roleId).length;
  }

  bool isRoleFull(String roleId, int max) {
    return countRole(roleId) >= max;
  }

  bool isComplete(int playerCount) {
    return state.length == playerCount;
  }

  // 🔥 AUTO ASSIGN
  void autoAssign(
    List<String> playerIds,
    Map<String, int> roleCount,
  ) {
    final List<String> roles = [];

    roleCount.forEach((roleId, count) {
      for (int i = 0; i < count; i++) {
        roles.add(roleId);
      }
    });

    roles.shuffle(Random());

    final Map<String, String> result = {};

    for (int i = 0; i < playerIds.length; i++) {
      result[playerIds[i]] = roles[i];
    }

    state = result;
  }

  bool isRoleAvailable(String roleId, int max) {
    final current = countRole(roleId);
    return current < max;
  }

  void reset() {
    state = {};
  }

  void clear() {
    state = {};
  }
}