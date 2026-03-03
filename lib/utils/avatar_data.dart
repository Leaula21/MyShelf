import 'package:flutter/material.dart';

class AppAvatar {
  final String id;
  final Color color;
  final IconData icon;
  const AppAvatar({required this.id, required this.color, required this.icon});
}

class AvatarData {
  static const List<AppAvatar> list = [
    AppAvatar(id: 'avatar_1',  color: Color(0xFFECC77D), icon: Icons.person),
    AppAvatar(id: 'avatar_2',  color: Color(0xFFE8A38C), icon: Icons.auto_stories),
    AppAvatar(id: 'avatar_3',  color: Color(0xFF7BA3C9), icon: Icons.favorite),
    AppAvatar(id: 'avatar_4',  color: Color(0xFF9B8AC4), icon: Icons.star),
    AppAvatar(id: 'avatar_5',  color: Color(0xFF8DC9A3), icon: Icons.local_florist),
    AppAvatar(id: 'avatar_6',  color: Color(0xFFD4A374), icon: Icons.wb_sunny),
    AppAvatar(id: 'avatar_7',  color: Color(0xFF6B8DB8), icon: Icons.explore),
    AppAvatar(id: 'avatar_8',  color: Color(0xFFE8849C), icon: Icons.music_note),
    AppAvatar(id: 'avatar_9',  color: Color(0xFFDDA8CF), icon: Icons.spa),
    AppAvatar(id: 'avatar_10', color: Color(0xFF8CB8A8), icon: Icons.coffee),
    AppAvatar(id: 'avatar_11', color: Color(0xFFB89AC4), icon: Icons.nightlight_round),
    AppAvatar(id: 'avatar_12', color: Color(0xFF7BA3B0), icon: Icons.psychology),
  ];

  static AppAvatar get(String? id) {
    if (id == null) return list.first;
    return list.firstWhere((a) => a.id == id, orElse: () => list.first);
  }

  static Widget build(String? avatarId, {double size = 100}) {
    final avatar = get(avatarId);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: avatar.color, shape: BoxShape.circle),
      child: Icon(avatar.icon, size: size * 0.5, color: Colors.white),
    );
  }
}
