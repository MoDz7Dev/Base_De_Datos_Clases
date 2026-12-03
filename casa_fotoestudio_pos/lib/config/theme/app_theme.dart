import 'package:flutter/material.dart';

const Color _customColor = Color(0xFF49149F);
const Color kBackgroundColor = Color(0xFFF6F6F6);
const Color kPrimaryColor = Color(0xFF2d77ee);
const Color kTextSecondary = Color(0xFF6B7280);
const Color kTextPrimary = Color(0xFF111827);
const Color kBorderColor = Color(0xFFE5E5EA);

const List<Color> _colorTheme = [
  _customColor,
  Colors.blue,
  Colors.teal
];

class AppTheme {
  ThemeData theme() {
    return ThemeData(
      useMaterial3: true,
      colorSchemeSeed: _colorTheme[2],
      fontFamily: 'PlusJakartaSans',
    );
  }
}