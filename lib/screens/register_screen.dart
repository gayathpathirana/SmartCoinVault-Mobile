// ==========================================
// SMART COIN VAULT
// FILE: register_screen.dart
// PURPOSE: Register a new user and save details
// ==========================================

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../services/account_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Controllers get the values entered by the user.
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // Save the user's registration details.
  Future<void> registerUser() async {
    String name = nameController.text.trim();
    String email = emailController.text.trim();
    String password = passwordController.text;

    // Check that all fields are completed.
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    // Create a separate account using AccountService.
    final success = await AccountService.registerUser(
      name: name,
      email: email,
      password: password,
    );

    if (!mounted) return;

    // Check whether the email is already registered.
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This email is already registered'),
        ),
      );
      return;
    }

    // Show successful registration message.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Registration successful!')),
    );

    // Return to the login screen.
    Navigator.pop(context);
  }

  @override
  void dispose() {
    // Release controllers when the screen closes.
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(
                  Icons.account_balance_wallet,
                  color: AppColors.blue,
                  size: 70,
                ),

                const SizedBox(height: 20),

                const Text(
                  'CREATE ACCOUNT',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 30),

                // Full name field.
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    hintText: 'Full Name',
                    filled: true,
                    fillColor: AppColors.card,
                  ),
                ),

                const SizedBox(height: 15),

                // Email field.
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'Email Address',
                    filled: true,
                    fillColor: AppColors.card,
                  ),
                ),

                const SizedBox(height: 15),

                // Password field.
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    hintText: 'Password',
                    filled: true,
                    fillColor: AppColors.card,
                  ),
                ),

                const SizedBox(height: 25),

                // Register button.
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: registerUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.blue,
                    ),
                    child: const Text(
                      'REGISTER',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 17,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}