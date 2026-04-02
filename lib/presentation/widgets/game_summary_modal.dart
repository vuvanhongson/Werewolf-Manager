import 'package:flutter/material.dart';
import 'package:flutter_app/domain/models/role.dart';
import 'package:flutter_app/presentation/screens/assign_role_screen.dart';
import 'package:flutter_app/presentation/screens/role_reveal_screen.dart';
import '../../data/role_config.dart';

class GameSummaryModal extends StatelessWidget {
  final List players;
  final Map<String, int> roleCount;

  const GameSummaryModal({
    super.key,
    required this.players,
    required this.roleCount,
  });

  @override
  Widget build(BuildContext context) {
    final totalRoles =
        roleCount.values.fold(0, (a, b) => a + b);

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Color(0xFF1E1B2E),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          // 🔥 HANDLE
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // 🔥 TITLE
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Colors.deepPurple,
                child: Icon(Icons.info_outline),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Thông tin trước khi bắt đầu",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "${players.length} người chơi • $totalRoles thẻ bài",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                    ),
                  ),
                ],
              )
            ],
          ),

          const SizedBox(height: 16),

          // 🔥 CONTENT
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildRoleSection(),
                  const SizedBox(height: 12),
                  _buildPlayerSection(),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 🔥 BUTTON
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Quay lại"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: Colors.deepPurple,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AssignRoleScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.style),
                  label: const Text("Chia bài"),
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  // ---------------- ROLE ----------------
  Widget _buildRoleSection() {
    final roles = allRoles
        .where((e) => roleCount[e.id] != null && roleCount[e.id]! > 0)
        .toList();

    final villager = roles.where((e) => e.team == RoleTeam.villager).toList();
    final wolf = roles.where((e) => e.team == RoleTeam.werewolf).toList();
    final third = roles.where((e) => e.team == RoleTeam.third).toList();

    return Container(
      width: double.infinity, // 🔥 QUAN TRỌNG
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔥 HEADER
          Row(
            children: const [
              Icon(Icons.style, size: 18),
              SizedBox(width: 8),
              Text("Bộ bài", style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),

          const SizedBox(height: 16),

          if (villager.isNotEmpty)
            _buildRoleGroup("PHE DÂN LÀNG", Colors.blue, villager),

          if (wolf.isNotEmpty) _buildRoleGroup("PHE SÓI", Colors.red, wolf),

          if (third.isNotEmpty)
            _buildRoleGroup("PHE THỨ 3", Colors.purple, third),
        ],
      ),
    );
  }

  // ---------------- GROUP ROLE ----------------

  Widget _buildRoleGroup(String title, Color color, List roles) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔥 TITLE
          Row(
            children: [
              Icon(Icons.shield, color: color, size: 18),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // 🔥 CHIP LIST
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: roles.map<Widget>((role) {
              final count = roleCount[role.id]!;

              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withOpacity(0.4)),
                ),
                child: Text(
                  "${role.name} ×$count",
                  style: TextStyle(color: color),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ---------------- PLAYER ----------------
  Widget _buildPlayerSection() {
    final names = players.map((e) => e.name).join(", ");

    return Container(
      width: double.infinity, // 🔥 QUAN TRỌNG
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.groups, color: Colors.green),
              SizedBox(width: 8),
              Text(
                "Người chơi",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(names, style: TextStyle(color: Colors.white.withOpacity(0.7))),
        ],
      ),
    );
  }
}