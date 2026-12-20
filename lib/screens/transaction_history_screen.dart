
import 'dart:convert';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../services/account_service.dart';

class TransactionHistoryScreen extends StatefulWidget {
  // Refresh the page when the user changes tabs.
  const TransactionHistoryScreen({
    super.key,
    this.refreshToken = 0,
  });

  final int refreshToken;

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState
    extends State<TransactionHistoryScreen> {

  // Store all transaction records.
  List<Map<String, dynamic>> transactions = [];

  bool isLoading = true;

  // Calculate the total deposited amount.
  double get totalDeposited {
    return transactions.fold(
      0.0,
          (total, item) =>
      total + ((item['amount'] as num?)?.toDouble() ?? 0),
    );
  }

  @override
  void initState() {
    super.initState();
    loadTransactions();
  }

  // Reload history whenever the refresh token changes.
  @override
  void didUpdateWidget(covariant TransactionHistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.refreshToken != widget.refreshToken) {
      loadTransactions();
    }
  }

  // Load transactions belonging to the logged-in user.
  Future<void> loadTransactions() async {
    final savedData =
    await AccountService.getString('transactions');

    List<Map<String, dynamic>> loadedTransactions = [];

    if (savedData != null) {
      try {
        final List<dynamic> decodedData = jsonDecode(savedData);

        loadedTransactions = decodedData
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      } catch (error) {
        loadedTransactions = [];
      }
    }

    if (!mounted) return;

    setState(() {
      transactions = loadedTransactions;
      isLoading = false;
    });
  }

  // Save transaction records for the current user.
  Future<void> saveTransactions() async {
    await AccountService.setString(
      'transactions',
      jsonEncode(transactions),
    );
  }

  // Format transaction date and time.
  String formatDate(String dateValue) {
    try {
      final date = DateTime.parse(dateValue);
      final localDate = date.toLocal();

      final day = localDate.day.toString().padLeft(2, '0');
      final month = localDate.month.toString().padLeft(2, '0');
      final year = localDate.year;

      final hour = localDate.hour.toString().padLeft(2, '0');
      final minute = localDate.minute.toString().padLeft(2, '0');

      return '$year-$month-$day  $hour:$minute';
    } catch (error) {
      return dateValue;
    }
  }

  // Show confirmation before clearing history.
  Future<void> confirmClearHistory() async {
    if (transactions.isEmpty) return;

    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: const Text(
            'Clear Transaction History?',
            style: TextStyle(color: AppColors.white),
          ),
          content: const Text(
            'This will permanently remove all transaction records '
                'from your account.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Clear History',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (shouldClear == true) {
      setState(() {
        transactions.clear();
      });

      await saveTransactions();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transaction history cleared.'),
        ),
      );
    }
  }

  // Display a single transaction card.
  Widget transactionCard(Map<String, dynamic> item) {
    final amount = (item['amount'] as num?)?.toDouble() ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          // Deposit icon.
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: AppColors.blue.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.savings,
              color: AppColors.blue,
              size: 26,
            ),
          ),

          const SizedBox(width: 14),

          // Transaction information.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title']?.toString() ?? 'Coin Deposit',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  formatDate(item['date']?.toString() ?? ''),
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  item['quantity']?.toString() ?? '',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Deposited amount.
          Text(
            '+ Rs. ${amount.toStringAsFixed(2)}',
            style: const TextStyle(
              color: AppColors.green,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,

      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: AppColors.white,
        title: const Text('Transaction History'),
        centerTitle: true,

        // Clear history action.
        actions: [
          IconButton(
            onPressed: transactions.isEmpty
                ? null
                : confirmClearHistory,
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Clear History',
          ),
        ],
      ),

      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: AppColors.blue,
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page heading.
            const Text(
              'YOUR ACTIVITY',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'View your previous coin deposits.',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 25),

            // Total deposited amount.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.blue,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TOTAL DEPOSITED',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'Rs. ${totalDeposited.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 29,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Recent transactions heading.
            const Text(
              'RECENT TRANSACTIONS',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            // Show transaction records or empty message.
            if (transactions.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.receipt_long,
                      color: Colors.white38,
                      size: 48,
                    ),

                    SizedBox(height: 12),

                    Text(
                      'No Transactions Yet',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 6),

                    Text(
                      'Your coin deposits will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...transactions.map(transactionCard),
          ],
        ),
      ),
    );
  }
}
