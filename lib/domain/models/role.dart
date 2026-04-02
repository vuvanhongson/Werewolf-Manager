import 'package:flutter/material.dart';

enum RoleTeam { villager, werewolf, third }

class Role {
  final String id;
  final String name;
  final RoleTeam team;
  final int max;
  final String description;
  final IconData icon;

  Role({
    required this.id,
    required this.name,
    required this.team,
    required this.max,
    required this.description,
    required this.icon,
  });
}