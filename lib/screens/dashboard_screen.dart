// ==========================================
// SMART COIN VAULT
// FILE: dashboard_screen.dart
// PURPOSE: Display savings and coin information
// ==========================================

import 'dart:convert';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../services/account_service.dart';
import 'coin_summary_screen.dart';
import 'savings_goals_screen.dart';
import 'transaction_history_screen.dart';
import 'settings_screen.dart';

// Main dashboard with bottom navigation.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedIndex = 0;
  int refreshToken = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: [
          DashboardContent(refreshToken: refreshToken),
          const CoinSummaryScreen(),

          // Pass refreshToken to update savings goals.
          SavingsGoalsScreen(refreshToken: refreshToken),

          TransactionHistoryScreen(refreshToken: refreshToken),
          const SettingsScreen(),
        ],
      ),

      // Bottom navigation.
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.card,
        selectedItemColor: AppColors.blue,
        unselectedItemColor: Colors.white60,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
            refreshToken++;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.monetization_on),
            label: 'Coins',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.flag),
            label: 'Goals',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

// Dashboard home content.
class DashboardContent extends StatefulWidget {
  final int refreshToken;

  const DashboardContent({
    super.key,
    required this.refreshToken,
  });

  @override
  State<DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<DashboardContent> {
  String userName = 'User';

  Map<String, int> coinCounts = {
    '1': 0,
    '2': 0,
    '5': 0,
    '10': 0,
  };

  bool isLoading = true;

  // Calculate total savings from coin quantities.
  double get totalSavings {
    return (coinCounts['1'] ?? 0) * 1 +
        (coinCounts['2'] ?? 0) * 2 +
        (coinCounts['5'] ?? 0) * 5 +
        (coinCounts['10'] ?? 0) * 10;
  }

  @override
  void initState() {
    super.initState();
    loadDashboardData();
  }

  // Refresh information when changing dashboard tabs.
  @override
  void didUpdateWidget(covariant DashboardContent oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.refreshToken != widget.refreshToken) {
      loadDashboardData();
    }
  }

  // Read the current user's information.
  Future<void> loadDashboardData() async {
    final savedData =
    await AccountService.getString('coin_counts');

    final savedName =
    await AccountService.getString('user_name');

    Map<String, int> loadedCounts = {
      '1': 0,
      '2': 0,
      '5': 0,
      '10': 0,
    };

    // Convert saved coin data into numbers.
    if (savedData != null) {
      final Map<String, dynamic> data =
      Map<String, dynamic>.from(jsonDecode(savedData));

      loadedCounts = {
        '1': (data['1'] as num?)?.toInt() ?? 0,
        '2': (data['2'] as num?)?.toInt() ?? 0,
        '5': (data['5'] as num?)?.toInt() ?? 0,
        '10': (data['10'] as num?)?.toInt() ?? 0,
      };
    }

    if (!mounted) return;

    setState(() {
      userName = savedName ?? 'User';
      coinCounts = loadedCounts;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.navy,
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.navy,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // App title.
              const Text(
                'SMART COIN VAULT',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              // Welcome message.
              Text(
                'Welcome back, $userName!',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 30),

              // Total savings card.
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: AppColors.blue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TOTAL SAVINGS',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'LKR ${totalSavings.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Keep growing your savings!',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Coin summary title.
              const Text(
                'COIN SUMMARY',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              // First row of coin cards.
              Row(
                children: [
                  Expanded(
                    child: coinCard(
                      'Rs. 1',
                      coinCounts['1'] ?? 0,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: coinCard(
                      'Rs. 2',
                      coinCounts['2'] ?? 0,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Second row of coin cards.
              Row(
                children: [
                  Expanded(
                    child: coinCard(
                      'Rs. 5',
                      coinCounts['5'] ?? 0,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: coinCard(
                      'Rs. 10',
                      coinCounts['10'] ?? 0,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // Device connection status.
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.wifi,
                      color: AppColors.green,
                      size: 28,
                    ),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DEVICE STATUS',
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Not connected yet',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              // Demo information.
              const Center(
                child: Text(
                  'Demo data - awaiting ESP32 connection',
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Reusable coin information card.
  Widget coinCard(String title, int count) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.monetization_on,
            color: AppColors.blue,
            size: 30,
          ),

          const SizedBox(height: 12),

          Text(
            title,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            count.toString(),
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}