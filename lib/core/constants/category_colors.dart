import 'package:flutter/material.dart';

class CategoryColors {
  static const Map<int, Color> colors = {
    0: Color(0xFF00C853), // Health - green
    1: Color(0xFF2979FF), // Work - blue
    2: Color(0xFFFF6D00), // Personal - orange
    3: Color(0xFFAA00FF), // Learning - purple
    4: Color(0xFF546E7A), // Other - blue-grey
  };

  static const List<String> labels = [
    'Health',
    'Work',
    'Personal',
    'Learning',
    'Other',
  ];

  static const List<IconData> icons = [
    Icons.favorite,
    Icons.work,
    Icons.person,
    Icons.school,
    Icons.more_horiz,
  ];

  static Color forCategory(int category) =>
      colors[category] ?? const Color(0xFF546E7A);

  static String labelFor(int category) =>
      category < labels.length ? labels[category] : 'Other';
}
