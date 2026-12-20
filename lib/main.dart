
// ==========================================
// SMART COIN VAULT
// FILE: main.dart
// PURPOSE: Start the Smart Coin Vault app
// ==========================================

import 'package:flutter/material.dart';

// Import the application theme
import 'theme/app_theme.dart';

// Import the login screen
import 'screens/login_screen.dart';

// Import the registration screen


void main() {
  // Start the Flutter application
  runApp(const SmartCoinVaultApp());
}

// Main application widget
class SmartCoinVaultApp extends StatelessWidget {
  const SmartCoinVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Application name
      title: 'Smart Coin Vault',

      // Remove the debug banner
      debugShowCheckedModeBanner: false,

      // Apply the dark application theme
      theme: AppTheme.darkTheme,

      // Display the login screen first
      home: const LoginScreen(),
    );
  }
}
