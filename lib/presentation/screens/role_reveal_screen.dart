import 'package:flutter/material.dart';
import 'package:flutter_app/domain/models/role.dart';
import 'package:flutter_app/presentation/widgets/rotation_y.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/player.dart';
import '../providers/player_provider.dart';
import '../providers/assign_role_provider.dart';
import '../../data/role_config.dart';

class RoleRevealScreen extends ConsumerStatefulWidget {
  const RoleRevealScreen({super.key});

  @override
  ConsumerState<RoleRevealScreen> createState() =>
      _RoleRevealScreenState();
}

class _RoleRevealScreenState
    extends ConsumerState<RoleRevealScreen> {
  int currentIndex = 0;
  bool revealed = false;

  final passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final players = ref.watch(playerProvider);
    final assigned = ref.watch(assignRoleProvider);

    if (players.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("No players")),
      );
    }

    final player = players[currentIndex];
    final roleId = assigned[player.id];
    // final role = allRoles.firstWhere((e) => e.id == roleId);
    if (roleId == null) {
      return const Scaffold(body: Center(child: Text("Chưa chia role")));
    }

    final role = allRoles.firstWhere(
      (e) => e.id == roleId,
      orElse: () => Role(
        id: 'unknown',
        name: 'Không xác định',
        team: RoleTeam.villager,
        max: 0,
        description: '',
        icon: Icons.error,
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFF0F0B1F),
      appBar: AppBar(
        title: Text("Lượt ${currentIndex + 1}/${players.length}"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              player.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 24),

            if (!revealed) _buildPasswordInput(),

            if (revealed) _buildCard(role),

            const Spacer(),

            if (revealed)
              ElevatedButton(
                onPressed: _nextPlayer,
                child: const Text("Tiếp theo"),
              )
          ],
        ),
      ),
    );
  }

  // ---------------- PASSWORD ----------------
  Widget _buildPasswordInput() {
    return Column(
      children: [
        const Text("Nhập mật khẩu để xem role"),
        const SizedBox(height: 12),
        TextField(
          controller: passwordController,
          keyboardType: TextInputType.number,
          obscureText: true,
          maxLength: 3,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () {
            // 🔥 TẠM CHO PASS (sau sẽ check thật)
            if (passwordController.text.length == 3) {
              setState(() {
                revealed = true;
              });
            }
          },
          child: const Text("Xác nhận"),
        )
      ],
    );
  }

  // ---------------- CARD ----------------
  Widget _buildCard(role) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      transitionBuilder: (child, animation) {
        return RotationYTransition(
          turns: animation,
          child: child,
        );
      },
      child: Container(
        key: ValueKey(revealed),
        width: 200,
        height: 300,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [Colors.deepPurple, Colors.black],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Text(
            role.name,
            style: const TextStyle(
              fontSize: 20,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- NEXT ----------------
  void _nextPlayer() {
    if (currentIndex < ref.read(playerProvider).length - 1) {
      setState(() {
        currentIndex++;
        revealed = false;
        passwordController.clear();
      });
    } else {
      Navigator.pop(context);
    }
  }
}