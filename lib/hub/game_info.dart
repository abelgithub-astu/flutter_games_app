import 'package:flutter/material.dart';

class GameInfo {
  final String id;
  final String title;
  final String subtitle;
  final String emoji;
  final String description;
  final String skill;
  final Color accentColor;
  final Color bgColor;
  final bool unlocked;
  final WidgetBuilder screenBuilder;

  const GameInfo({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.description,
    required this.skill,
    required this.accentColor,
    required this.bgColor,
    required this.unlocked,
    required this.screenBuilder,
  });
}
