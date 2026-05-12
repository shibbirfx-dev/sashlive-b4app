import 'package:flutter/material.dart';

class AchievementModel {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final int points;
  final int progress;
  final int target;
  final bool isUnlocked;
  final DateTime? unlockedAt;
  final String category;
  final String rarity; // common, rare, epic, legendary

  AchievementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.points,
    required this.progress,
    required this.target,
    required this.isUnlocked,
    this.unlockedAt,
    required this.category,
    required this.rarity,
  });

  double get progressPercentage => target > 0 ? (progress / target) : 0.0;

  factory AchievementModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return AchievementModel(
      id: id ?? map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      icon: _parseIcon(map['icon']),
      color: _parseColor(map['color']),
      points: map['points'] ?? 0,
      progress: map['progress'] ?? 0,
      target: map['target'] ?? 1,
      isUnlocked: map['isUnlocked'] ?? false,
      unlockedAt: map['unlockedAt'] != null
          ? (map['unlockedAt'] is DateTime
              ? map['unlockedAt'] as DateTime
              : (map['unlockedAt'] is String
                  ? DateTime.parse(map['unlockedAt'] as String)
                  : (map['unlockedAt'] as dynamic).toDate()))
          : null,
      category: map['category'] ?? 'General',
      rarity: map['rarity'] ?? 'common',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon.codePoint,
      'color': color.toARGB32(),
      'points': points,
      'progress': progress,
      'target': target,
      'isUnlocked': isUnlocked,
      'unlockedAt': unlockedAt?.toIso8601String(),
      'category': category,
      'rarity': rarity,
    };
  }

  static IconData _parseIcon(dynamic icon) {
    if (icon is IconData) return icon;
    if (icon is int) return IconData(icon, fontFamily: 'MaterialIcons');
    return Icons.emoji_events_rounded;
  }

  static Color _parseColor(dynamic color) {
    if (color is Color) return color;
    if (color is int) return Color(color);
    if (color is String) {
      final hex = color.replaceAll('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    }
    return Colors.amber;
  }

  AchievementModel copyWith({
    String? id,
    String? title,
    String? description,
    IconData? icon,
    Color? color,
    int? points,
    int? progress,
    int? target,
    bool? isUnlocked,
    DateTime? unlockedAt,
    String? category,
    String? rarity,
  }) {
    return AchievementModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      points: points ?? this.points,
      progress: progress ?? this.progress,
      target: target ?? this.target,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      category: category ?? this.category,
      rarity: rarity ?? this.rarity,
    );
  }
}
