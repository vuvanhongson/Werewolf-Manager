import 'package:flutter/material.dart';
import '../../domain/models/role.dart';

class RoleCard extends StatelessWidget {
  final Role role;
  final int count;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  const RoleCard({
    super.key,
    required this.role,
    required this.count,
    required this.onIncrease,
    required this.onDecrease,
  });

  Color getColor() {
    switch (role.team) {
      case RoleTeam.villager:
        return Colors.blue;
      case RoleTeam.werewolf:
        return Colors.red;
      case RoleTeam.third:
        return Colors.purple;
    }
  }

  // IconData getIcon() {
  //   switch (role.id) {
  //     case 'villager':
  //       return Icons.person_outline;
  //     case 'seer':
  //       return Icons.remove_red_eye;
  //     case 'witch':
  //       return Icons.auto_fix_high;
  //     case 'guard':
  //       return Icons.shield;
  //     case 'wolf':
  //       return Icons.pets;
  //     case 'alpha_wolf':
  //       return Icons.whatshot;
  //     case 'cupid':
  //       return Icons.favorite_border;
  //     default:
  //       return Icons.help_outline;
  //   }
  // }

  // String getDescription() {
  //   switch (role.id) {
  //     case 'villager':
  //       return "Không có chức năng";
  //     case 'seer':
  //       return "Soi 1 người mỗi đêm";
  //     case 'witch':
  //       return "Cứu hoặc giết 1 người";
  //     case 'guard':
  //       return "Bảo vệ 1 người mỗi đêm";
  //     case 'wolf':
  //       return "Cắn người mỗi đêm";
  //     case 'alpha_wolf':
  //       return "Sói mạnh hơn";
  //     case 'cupid':
  //       return "Ghép đôi 2 người";
  //     default:
  //       return "";
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    final color = getColor();
    final isActive = count > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? color : Colors.white12,
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          // 🔥 ICON
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            // child: Icon(getIcon(), color: color),
            child: Icon(role.icon , color: color, size: 28),
          ),

          const SizedBox(width: 12),

          // 🔥 TEXT
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  role.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  // getDescription(),
                  role.description,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),

          // 🔥 STEPPER
          _Stepper(
            count: count,
            onIncrease: onIncrease,
            onDecrease: onDecrease,
          ),
        ],
      ),
    );
  }
}

// ---------------- STEPPER ----------------
class _Stepper extends StatelessWidget {
  final int count;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  const _Stepper({
    required this.count,
    required this.onIncrease,
    required this.onDecrease,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onDecrease,
            icon: const Icon(Icons.remove),
          ),
          Text(
            "$count",
            style: const TextStyle(fontSize: 16),
          ),
          IconButton(
            onPressed: onIncrease,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}