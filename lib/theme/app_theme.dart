// ==========================================
// SMART COIN VAULT
// FILE: app_theme.dart
// PURPOSE: Set the common design of the app
// ==========================================

import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {

  // Main application theme
  static ThemeData darkTheme = ThemeData(

    // Enable dark mode
    brightness: Brightness.dark,

    // Set the main background colour
    scaffoldBackgroundColor: AppColors.navy,

    // Set the default font colour
    colorScheme: const ColorScheme.dark(
      primary: AppColors.blue,
      surface: AppColors.card,
    ),

    // Set the default app font
    fontFamily: 'Roboto',
  );
}