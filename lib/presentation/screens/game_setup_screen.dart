import 'package:flutter/material.dart';
// import 'package:flutter_app/presentation/screens/assign_role_screen.dart';
import 'package:flutter_app/presentation/widgets/game_summary_modal.dart';
import 'package:flutter_app/presentation/widgets/role_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/role_config.dart';
import '../../domain/models/role.dart';
import '../providers/game_setup_provider.dart';
import '../providers/player_provider.dart';

class GameSetupScreen extends ConsumerWidget {
  const GameSetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roles = ref.watch(gameSetupProvider);
    final players = ref.watch(playerProvider);

    final notifier = ref.read(gameSetupProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Cài đặt ván chơi"),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                _buildSection(
                    "Phe dân làng",
                    allRoles
                        .where((e) => e.team == RoleTeam.villager)
                        .toList(),
                    roles,
                    notifier),
                _buildSection(
                    "Phe sói",
                    allRoles
                        .where((e) => e.team == RoleTeam.werewolf)
                        .toList(),
                    roles,
                    notifier),
                _buildSection(
                    "Phe thứ 3",
                    allRoles
                        .where((e) => e.team == RoleTeam.third)
                        .toList(),
                    roles,
                    notifier),
              ],
            ),
          ),

          // 🔥 FOOTER
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  "Tổng role: ${notifier.getTotal()} / ${players.length}",
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: notifier.validate(players.length)
                      ? () {
                          showGameSummaryModal(
                            context,
                            players,
                            ref.read(gameSetupProvider),
                          );
                        }
                      : null,
                  child: const Text("Bắt đầu"),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Color _getTeamColor(RoleTeam team) {
    switch (team) {
      case RoleTeam.villager:
        return Colors.blue;
      case RoleTeam.werewolf:
        return Colors.red;
      case RoleTeam.third:
        return Colors.purple;
    }
  }

  void showGameSummaryModal(
    BuildContext context,
    List players,
    Map<String, int> roleCount,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => GameSummaryModal(players: players, roleCount: roleCount),
    );
  }

  Widget _buildSection(
    String title,
    List<Role> roles,
    Map<String, int> selected,
    GameSetupNotifier notifier,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔥 TITLE
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: _getTeamColor(roles.first.team),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 🔥 LIST ROLE
          ...roles.map((role) {
            final count = selected[role.id] ?? 0;

            return RoleCard(
              role: role,
              count: count,
              onIncrease: () => notifier.increase(role),
              onDecrease: () => notifier.decrease(role),
            );
          }),
        ],
      ),
    );
  }
}