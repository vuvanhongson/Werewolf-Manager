import 'package:flutter/material.dart';

import '../domain/models/role.dart';

final allRoles = [
  // 🟢 DÂN
  Role(id: 'villager', name: 'Dân làng', team: RoleTeam.villager, max: 100, description: "Không có chức năng", icon: Icons.person_outline),
  Role(id: 'seer', name: 'Tiên tri', team: RoleTeam.villager, max: 1, description: "Soi 1 người mỗi đêm", icon: Icons.remove_red_eye),
  Role(id: 'witch', name: 'Phù thủy', team: RoleTeam.villager, max: 1, description: "Cứu hoặc giết 1 người", icon: Icons.auto_fix_high),
  Role(
    id: 'guard',
    name: 'Bảo vệ',
    team: RoleTeam.villager,
    max: 1,
    description: "Bảo vệ 1 người mỗi đêm",
    icon: Icons.shield,
  ),

  // 🔴 SÓI
  Role(id: 'wolf', name: 'Sói', team: RoleTeam.werewolf, max: 100, description: "Cắn người mỗi đêm", icon: Icons.pets),
  Role(id: 'alpha_wolf', name: 'Sói đầu đàn', team: RoleTeam.werewolf, max: 1, description: "Sói mạnh hơn", icon: Icons.whatshot),

  // 🟣 PHE 3
  Role(id: 'cupid', name: 'Cupid', team: RoleTeam.third, max: 1, description: 'Ghép đôi 2 người', icon: Icons.favorite_border),
];