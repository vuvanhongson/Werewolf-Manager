import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_app/domain/models/role.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/role_config.dart';
import '../../domain/models/player.dart';
import '../providers/player_provider.dart';
import '../providers/game_setup_provider.dart';
import '../providers/assign_role_provider.dart';

class AssignRoleScreen extends ConsumerWidget {
  const AssignRoleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final players = ref.watch(playerProvider);
    final roleCount = ref.watch(gameSetupProvider);
    final assigned = ref.watch(assignRoleProvider);

    final notifier = ref.read(assignRoleProvider.notifier);

    final assignedCount = assigned.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Chia bài thủ công"),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: players.length,
        itemBuilder: (context, index) {
          final player = players[index];

          return _buildPlayerItem(context, ref, player, roleCount, assigned);
        },
      ),

      // 🔥 FOOTER
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: notifier.isComplete(players.length)
              ? () {
                  Navigator.pushNamed(context, "/role-reveal");
                }
              : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Bắt đầu"),
              Text("Đã chia: $assignedCount / ${players.length}",
                  style: const TextStyle(fontSize: 8)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerItem(
    BuildContext context,
    WidgetRef ref,
    Player player,
    Map<String, int> roleCount,
    Map<String, String> assigned,
  ) {
    final notifier = ref.read(assignRoleProvider.notifier);

    final currentRoleId = assigned[player.id];

    final currentRole = allRoles
        .where((e) => e.id == currentRoleId)
        .cast<Role?>()
        .firstOrNull;

    final isSelected = currentRoleId != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isSelected ? Colors.green : Colors.white12),
      ),
      child: Row(
        children: [
          // 🔥 AVATAR
          FutureBuilder<String?>(
            future: _getFullPath(player.avatarFileName),
            builder: (context, snapshot) {
              final path = snapshot.data;
              final file = path != null ? File(path) : null;
              final exists = file?.existsSync() ?? false;

              return Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white24),
                ),
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.grey[800],
                  backgroundImage: exists ? FileImage(file!) : null,
                  child: !exists
                      ? Text(player.name.isNotEmpty ? player.name[0] : "?")
                      : null,
                ),
              );
            },
          ),

          const SizedBox(width: 12),

          // 🔥 NAME
          Expanded(
            child: Text(
              player.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16),
            ),
          ),

          const SizedBox(width: 8),

          // 🔥 ROLE BUTTON
          GestureDetector(
            onTap: () {
              _showRolePicker(context, ref, player, roleCount);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? Colors.deepPurple : Colors.grey[800],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Text(
                    currentRole?.name ?? "Chọn role",
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.expand_more, size: 16),
                ],
              ),
            ),
          ),

          // 🔥 CLEAR BUTTON
          if (isSelected)
            IconButton(
              onPressed: () {
                notifier.unassign(player.id);
              },
              icon: const Icon(Icons.close, color: Colors.red),
            ),
        ],
      ),
    );
  }

  void _showRolePicker(
    BuildContext context,
    WidgetRef ref,
    Player player,
    Map<String, int> roleCount,
  ) {
    final notifier = ref.read(assignRoleProvider.notifier);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      builder: (_) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: allRoles.map((role) {
            final max = roleCount[role.id] ?? 0;
            final current = notifier.countRole(role.id);

            final isDisabled = max == 0 || current >= max;

            return ListTile(
              enabled: !isDisabled,
              title: Text(role.name),
              subtitle: Text("$current / $max"),
              trailing: isDisabled ? const Icon(Icons.block) : null,
              onTap: isDisabled
                  ? null
                  : () {
                      notifier.assign(player.id, role.id);
                      Navigator.pop(context);
                    },
            );
          }).toList(),
        );
      },
    );
  }

  Future<String?> _getFullPath(String? fileName) async {
    if (fileName == null || fileName.isEmpty) return null;
    final dir = await getApplicationDocumentsDirectory();
    return "${dir.path}/$fileName";
  }

}