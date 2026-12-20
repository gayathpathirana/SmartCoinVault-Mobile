// ==========================================
// SMART COIN VAULT
// FILE: savings_goals_screen.dart
// PURPOSE: Display and manage savings goals
// ==========================================

import 'dart:convert';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../services/account_service.dart';

class SavingsGoalsScreen extends StatefulWidget {
  // Used to refresh savings when dashboard tabs change.
  final int refreshToken;

  const SavingsGoalsScreen({
    super.key,
    this.refreshToken = 0,
  });

  @override
  State<SavingsGoalsScreen> createState() =>
      _SavingsGoalsScreenState();
}

class _SavingsGoalsScreenState extends State<SavingsGoalsScreen> {
  // Actual savings calculated from saved coin quantities.
  double currentSavings = 0;

  // Default savings target.
  double targetAmount = 37500;

  // Controller for entering a new target.
  final TextEditingController goalController =
  TextEditingController();

  bool isLoading = true;
  bool isEditing = false;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadGoalAndSavings();
  }

  // Refresh data whenever the dashboard changes tabs.
  @override
  void didUpdateWidget(covariant SavingsGoalsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.refreshToken != widget.refreshToken) {
      loadGoalAndSavings();
    }
  }

  @override
  void dispose() {
    goalController.dispose();
    super.dispose();
  }

  // Load the current user's target and coin savings.
  Future<void> loadGoalAndSavings() async {
    final savedData =
    await AccountService.getString('coin_counts');

    final savedTarget =
    await AccountService.getDouble('target_amount');

    double calculatedSavings = 0;

    if (savedData != null) {
      final Map<String, dynamic> data =
      Map<String, dynamic>.from(jsonDecode(savedData));

      // Calculate total value of all coin denominations.
      calculatedSavings =
          ((data['1'] as num?)?.toInt() ?? 0) * 1 +
              ((data['2'] as num?)?.toInt() ?? 0) * 2 +
              ((data['5'] as num?)?.toInt() ?? 0) * 5 +
              ((data['10'] as num?)?.toInt() ?? 0) * 10;
    }

    if (!mounted) return;

    setState(() {
      targetAmount = savedTarget ?? 37500;
      currentSavings = calculatedSavings;
      isLoading = false;
    });
  }

  // Open the goal editing section.
  void startEditing() {
    goalController.text = targetAmount.toStringAsFixed(0);

    setState(() {
      isEditing = true;
    });
  }

  // Save the new target amount for this user.
  Future<void> saveGoal() async {
    final newAmount = double.tryParse(goalController.text.trim());

    if (newAmount == null || newAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid target amount.'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      // Save the goal using the current user's storage.
      await AccountService.setDouble('target_amount', newAmount);

      if (!mounted) return;

      setState(() {
        targetAmount = newAmount;
        isEditing = false;
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Savings goal updated successfully!'),
          backgroundColor: AppColors.green,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save the goal. Please try again.'),
        ),
      );
    }
  }

  // Calculate savings progress.
  double get progress {
    if (targetAmount <= 0) return 0;

    return (currentSavings / targetAmount).clamp(0.0, 1.0);
  }

  // Reusable card for savings amounts.
  Widget amountCard(String title, double amount) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Rs. ${amount.toStringAsFixed(2)}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final remaining =
    (targetAmount - currentSavings).clamp(0.0, double.infinity);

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
        title: const Text('Savings Goals'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 15),

            // Circular savings progress.
            SizedBox(
              width: 220,
              height: 220,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 15,
                      backgroundColor: AppColors.card,
                      valueColor: const AlwaysStoppedAnimation(
                        AppColors.green,
                      ),
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${(progress * 100).round()}%',
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'Completed',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Current target amount.
            const Text(
              'TARGET AMOUNT',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Rs. ${targetAmount.toStringAsFixed(2)}',
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            // Current savings and remaining amount.
            Row(
              children: [
                Expanded(
                  child: amountCard('Current Savings', currentSavings),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: amountCard('Remaining', remaining),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // Goal editing section.
            if (isEditing)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'SET YOUR SAVINGS TARGET',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    TextField(
                      controller: goalController,
                      keyboardType:
                      const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(
                        color: AppColors.white,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Target Amount (LKR)',
                        labelStyle: const TextStyle(
                          color: Colors.white70,
                        ),
                        prefixText: 'Rs. ',
                        prefixStyle: const TextStyle(
                          color: AppColors.white,
                        ),
                        filled: true,
                        fillColor: AppColors.navy,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: isSaving
                                ? null
                                : () {
                              setState(() {
                                isEditing = false;
                              });
                            },
                            child: const Text('CANCEL'),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: ElevatedButton(
                            onPressed: isSaving ? null : saveGoal,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.blue,
                              foregroundColor: AppColors.white,
                            ),
                            child: isSaving
                                ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                                : const Text('SAVE'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else
            // Edit goal button.
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: startEditing,
                  icon: const Icon(Icons.edit),
                  label: const Text('EDIT GOAL'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.blue,
                    foregroundColor: AppColors.white,
                  ),
                ),
              ),

            const SizedBox(height: 20),

            // Goal history section.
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
                    Icons.history,
                    color: AppColors.blue,
                    size: 28,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Goal History',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white70,
                    size: 16,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}