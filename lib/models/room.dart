import 'package:flutter/material.dart';

enum RoomType {
  male,
  female,
  introvert,
  extrovert,
}

class Room {
  final RoomType type;
  final String title;
  final String description;
  final Color color;
  final IconData icon;

  Room({
    required this.type,
    required this.title,
    required this.description,
    required this.color,
    required this.icon,
  });

  String get id => type.name;

  static Room fromType(RoomType type) {
    switch (type) {
      case RoomType.male:
        return Room(
          type: RoomType.male,
          title: 'Male Lounge',
          description: 'A space for guys to chat.',
          color: const Color(0xFF3B82F6),
          icon: Icons.person,
        );
      case RoomType.female:
        return Room(
          type: RoomType.female,
          title: 'Female Lounge',
          description: 'A space for ladies to chat.',
          color: const Color(0xFFEC4899),
          icon: Icons.person_outline,
        );
      case RoomType.introvert:
        return Room(
          type: RoomType.introvert,
          title: 'Introvert Corner',
          description: 'Quiet, meaningful conversations.',
          color: const Color(0xFF10B981),
          icon: Icons.spa,
        );
      case RoomType.extrovert:
        return Room(
          type: RoomType.extrovert,
          title: 'Extrovert Central',
          description: 'High energy, fun vibes only!',
          color: const Color(0xFFF97316),
          icon: Icons.celebration,
        );
    }
  }

  static List<RoomType> getAccessibleRooms(String gender) {
    final commonRooms = [RoomType.introvert, RoomType.extrovert];
    if (gender == 'male') {
      return [RoomType.male, ...commonRooms];
    } else if (gender == 'female') {
      return [RoomType.female, ...commonRooms];
    }
    return commonRooms;
  }
}