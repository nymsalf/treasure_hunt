import 'package:flutter/material.dart';

enum SkillType { eliminateOption, extraTime, freeHint, bonusCoins }

enum AvatarVisualType { bravestone, ruby, shelly, finbar }

class AvatarModel {
  final String id;
  final String name;
  final String role;
  final String tagline;
  final String skillName;
  final String skillDescription;
  final SkillType skillType;
  final AvatarVisualType visualType;
  final Color primaryColor;
  final Color accentColor;

  const AvatarModel({
    required this.id,
    required this.name,
    required this.role,
    required this.tagline,
    required this.skillName,
    required this.skillDescription,
    required this.skillType,
    required this.visualType,
    required this.primaryColor,
    required this.accentColor,
  });
}