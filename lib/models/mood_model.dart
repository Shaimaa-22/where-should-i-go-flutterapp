import 'package:flutter/material.dart';

class Mood {
  final String emoji;
  final String label;
  final Color color;
  final Color lightColor;

  Mood({
    required this.emoji,
    required this.label,
    required this.color,
    required this.lightColor,
  });
}
