// ==========================================
// SMART COIN VAULT
// FILE: coin_summary_screen.dart
// PURPOSE: Manage coin quantities and values
// ==========================================

import 'dart:convert';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../services/account_service.dart';

class CoinSummaryScreen extends StatefulWidget {
  const CoinSummaryScreen({super.key});

  @override
  State<CoinSummaryScreen> createState() =>
      _CoinSummaryScreenState();
}

class _CoinSummaryScreenState extends State<CoinSummaryScreen> {
  // Available Sri Lankan coin denominations.
  final List<int> denominations = [1, 2, 5, 10];

  // Store the quantity of each coin.
  Map<String, int> coinCounts = {
    '1': 0,
    '2': 0,
    '5': 0,
    '10': 0,
  };

  bool isLoading = true;

  // Calculate the total number of coins.
  int get totalCoins {
    return coinCounts.values.fold(0, (sum, count) => sum + count);
  }

  // Calculate the total value of all coins.
  double get totalValue {
    double total = 0;

    for (int denomination in denominations) {
      total += denomination *
          (coinCounts[denomination.toString()] ?? 0);
    }

    return total;
  }

  @override
  void initState() {
    super.initState();
    loadCoinData();
  }

  // Load coin quantities belonging to the logged-in user.
  Future<void> loadCoinData() async {
    final savedData =
    await AccountService.getString('coin_counts');

    if (savedData != null) {
      final Map<String, dynamic> data =
      Map<String, dynamic>.from(jsonDecode(savedData));

      coinCounts = {
        '1': (data['1'] as num?)?.toInt() ?? 0,
        '2': (data['2'] as num?)?.toInt() ?? 0,
        '5': (data['5'] as num?)?.toInt() ?? 0,
        '10': (data['10'] as num?)?.toInt() ?? 0,
      };
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  // Save coin quantities for the current user.
  Future<void> saveCoinData() async {
    await AccountService.setString(
      'coin_counts',
      jsonEncode(coinCounts),
    );
  }

  // Add one demonstration coin.
  Future<void> addCoin(int denomination) async {
    final key = denomination.toString();

    setState(() {
      coinCounts[key] = (coinCounts[key] ?? 0) + 1;
    });

    // Save the updated coin quantities.
    await saveCoinData();

    // Load this user's existing transaction history.
    final savedTransactions =
    await AccountService.getString('transactions');

    List<dynamic> transactions = [];

    if (savedTransactions != null) {
      transactions = jsonDecode(savedTransactions);
    }

    // Record the new demonstration deposit.
    transactions.insert(0, {
      'title': 'Coin Deposit',
      'date': DateTime.now().toString().substring(0, 16),
      'quantity': '1 x Rs. $denomination coin',
      'amount': denomination.toDouble(),
    });

    // Save the updated transaction history.
    await AccountService.setString(
      'transactions',
      jsonEncode(transactions),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Rs. $denomination coin added successfully!'),
        backgroundColor: AppColors.card,
      ),
    );
  }

  // Display one coin denomination card.
  Widget coinCard(int denomination) {
    final quantity = coinCounts[denomination.toString()] ?? 0;
    final value = denomination * quantity;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xFF263D5C),
            child: Icon(
              Icons.monetization_on,
              color: AppColors.blue,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rs. $denomination Coin',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Quantity: $quantity',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'Value: Rs. ${value.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: AppColors.green,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          // Button to simulate adding one coin.
          IconButton(
            onPressed: () => addCoin(denomination),
            icon: const Icon(
              Icons.add_circle,
              color: AppColors.blue,
              size: 30,
            ),
          ),
        ],
      ),
    );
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
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: AppColors.white,
        title: const Text('Coin Summary'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Total coin value card.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.blue,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.account_balance_wallet,
                    color: AppColors.white,
                    size: 42,
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'TOTAL COIN VALUE',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Rs. ${totalValue.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 29,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    'Total Coins: $totalCoins',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'COIN BREAKDOWN',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Tap + to simulate adding a coin.',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 16),

            // Display all four coin types.
            ...denominations.map((denomination) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: coinCard(denomination),
              );
            }),

            const SizedBox(height: 10),

            const Text(
              'Demo mode: Coin deposits are simulated locally. '
                  'Real coin data will come from the ESP32 after '
                  'the physical device is connected.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white54,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}