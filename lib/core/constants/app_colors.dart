// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

/// Design tokens — hospital palette
abstract class AppColors {
  static const prussianBlue = Color(0xFF0A1128); // --prussian-blue
  static const deepNavy = Color(0xFF001F54); // --deep-navy
  static const yaleBlue = Color(0xFF034078); // --yale-blue
  static const cerulean = Color(0xFF1282A2); // --cerulean
  static const white = Color(0xFFFEFBFB); // --white

  // Derived semantic tokens
  static const primary = deepNavy;
  static const primaryDark = prussianBlue;
  static const secondary = yaleBlue;
  static const accent = cerulean;
  static const surface = white;
  static const background = white;

  static const textDark = prussianBlue;
  static const textGrey = yaleBlue;
  static const borderGrey = cerulean;

  static const dangerRed = Color(0xFFC1544D);
  static const dangerRedLight = Color(0xFFFBE9E9);
  static const warningOrange = Color(0xFFC98A4B);
  static const warningOrangeLight = Color(0xFFFFF0E0);

  static const successGreen = Color(0xFF2E7D32);
  static const successGreenLight = Color(0xFFE8F5E9);
  // Emergency banner — kept for backward compatibility.
  static const emergencyRed = Color(0xFFB93A3A);

  // Header / panel helpers
  static const headerCyan = cerulean;
  static const cyanPanel = Color(0xFFE3F2F5);
  static const loadingBlue = yaleBlue;

  // Keep legacy names pointing at the new palette so existing call sites
  // keep compiling without change.
  static const primaryCyan = cerulean;
  static const primaryCyanLight = cyanPanel;
  static const primaryCyanDark = yaleBlue;
  static const secondaryBlue = yaleBlue;
  static const secondaryBlueDark = deepNavy;
  static const secondaryBlueLight = Color(0xFFE3F2F5);
  static const backgroundGrey = Color(0xFFF4F8FB);
  static const cardGrey = Color(0xFFE3F2F5);
}
