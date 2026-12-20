// ==========================================
// SMART COIN VAULT
// FILE: settings_screen.dart
// PURPOSE: Manage account and vault settings
// ==========================================

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/app_colors.dart';
import '../services/account_service.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // User account information.
  String userName = 'User';
  String userEmail = '';

  // Selected profile picture path.
  String? profileImagePath;

  // Application settings.
  bool notificationsEnabled = true;
  bool deviceConnected = false;

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  // Load information belonging to the logged-in user.
  Future<void> loadSettings() async {
    final name = await AccountService.getString('user_name');
    final email = await AccountService.getString('user_email');
    final picture = await AccountService.getString('profile_image');
    final notifications =
    await AccountService.getBool('notifications_enabled');
    final device = await AccountService.getBool('device_connected');

    if (!mounted) return;

    setState(() {
      userName = name ?? 'User';
      userEmail = email ?? '';
      profileImagePath = picture;
      notificationsEnabled = notifications ?? true;
      deviceConnected = device ?? false;
    });
  }

  // Allow the user to select a picture from the gallery.
  Future<void> changeProfilePicture() async {
    try {
      final ImagePicker picker = ImagePicker();

      final XFile? selectedImage = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (selectedImage == null) return;

      // Save the picture path for this user only.
      await AccountService.setString(
        'profile_image',
        selectedImage.path,
      );

      if (!mounted) return;

      setState(() {
        profileImagePath = selectedImage.path;
      });

      showMessage('Profile picture updated!');
    } catch (e) {
      showMessage('Unable to select the picture.');
    }
  }

  // Save notification preference.
  Future<void> saveNotifications(bool value) async {
    await AccountService.setBool('notifications_enabled', value);

    if (!mounted) return;

    setState(() {
      notificationsEnabled = value;
    });
  }

  // Change demonstration device connection status.
  Future<void> toggleDeviceConnection() async {
    final newStatus = !deviceConnected;

    await AccountService.setBool('device_connected', newStatus);

    if (!mounted) return;

    setState(() {
      deviceConnected = newStatus;
    });

    showMessage(
      newStatus
          ? 'Demo device marked as connected.'
          : 'Device marked as disconnected.',
    );
  }

  // Show messages to the user.
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Display vault security information.
  void showVaultSecurity() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text(
          'Vault Security',
          style: TextStyle(color: AppColors.white),
        ),
        content: const Text(
          'Your Smart Coin Vault uses a PIN-based security concept. '
              'The physical ESP32 lock will be connected during hardware '
              'integration.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Change and save the four-digit PIN for this user.
  Future<void> changePin() async {
    final pinController = TextEditingController();
    final confirmController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text(
          'Change Vault PIN',
          style: TextStyle(color: AppColors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: pinController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'New 4-digit PIN',
              ),
            ),
            TextField(
              controller: confirmController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirm PIN',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final pin = pinController.text;
              final confirmPin = confirmController.text;

              if (!RegExp(r'^[0-9]{4}$').hasMatch(pin)) {
                showMessage('Enter a valid 4-digit PIN.');
                return;
              }

              if (pin != confirmPin) {
                showMessage('PINs do not match.');
                return;
              }

              Navigator.pop(dialogContext, true);
            },
            child: const Text('Save PIN'),
          ),
        ],
      ),
    );

    if (result == true) {
      await AccountService.setString('vault_pin', pinController.text);

      if (mounted) {
        showMessage('Vault PIN updated successfully.');
      }
    }

    pinController.dispose();
    confirmController.dispose();
  }

  // Display device connection information.
  void showDeviceConnection() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text(
          'Device Connection',
          style: TextStyle(color: AppColors.white),
        ),
        content: Text(
          'Status: ${deviceConnected ? 'Connected (Demo)' : 'Disconnected'}\n\n'
              'ESP32 Wi-Fi communication will be implemented '
              'during hardware integration.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              toggleDeviceConnection();
            },
            child: Text(
              deviceConnected ? 'Disconnect' : 'Connect Demo',
            ),
          ),
        ],
      ),
    );
  }

  // Display application information.
  void showAppInformation() {
    showAboutDialog(
      context: context,
      applicationName: 'Smart Coin Vault',
      applicationVersion: '1.0.0',
      applicationLegalese: 'University Group Project - 2026',
    );
  }

  // Log out without deleting the user's saved information.
  Future<void> logout() async {
    await AccountService.logout();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
          (route) => false,
    );
  }

  // Reusable section heading.
  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // Reusable settings option.
  Widget settingsOption({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: AppColors.blue,
        size: 24,
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          color: Colors.white60,
          fontSize: 12,
        ),
      ),
      trailing: trailing ??
          const Icon(
            Icons.arrow_forward_ios,
            color: Colors.white54,
            size: 15,
          ),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: AppColors.white,
        title: const Text('Settings & Vault Control'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User account section.
            sectionTitle('MY ACCOUNT'),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  // Profile picture with camera button.
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: AppColors.blue,
                        backgroundImage: profileImagePath != null &&
                            File(profileImagePath!).existsSync()
                            ? FileImage(File(profileImagePath!))
                            : null,
                        child: profileImagePath == null ||
                            !File(profileImagePath!).existsSync()
                            ? const Icon(
                          Icons.person,
                          color: AppColors.white,
                          size: 34,
                        )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: changeProfilePicture,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: AppColors.blue,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.card,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: AppColors.white,
                              size: 15,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(width: 15),

                  // Registered name and email.
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userName,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          userEmail.isEmpty ? 'Personal Account' : userEmail,
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 5),
                        GestureDetector(
                          onTap: changeProfilePicture,
                          child: const Text(
                            'Change profile picture',
                            style: TextStyle(
                              color: AppColors.blue,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Vault control section.
            sectionTitle('VAULT CONTROL'),

            Container(
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  settingsOption(
                    icon: Icons.lock,
                    title: 'Vault Security',
                    subtitle: 'View vault security information',
                    onTap: showVaultSecurity,
                  ),
                  const Divider(color: Colors.white12, height: 1),
                  settingsOption(
                    icon: Icons.password,
                    title: 'Change PIN',
                    subtitle: 'Update your four-digit vault PIN',
                    onTap: changePin,
                  ),
                  const Divider(color: Colors.white12, height: 1),
                  settingsOption(
                    icon: Icons.wifi,
                    title: 'Device Connection',
                    subtitle: deviceConnected
                        ? 'Connected (Demo)'
                        : 'Not connected',
                    onTap: showDeviceConnection,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Application settings section.
            sectionTitle('APPLICATION'),

            Container(
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  settingsOption(
                    icon: Icons.notifications,
                    title: 'Notifications',
                    subtitle: notificationsEnabled
                        ? 'Notifications are enabled'
                        : 'Notifications are disabled',
                    trailing: Switch(
                      value: notificationsEnabled,
                      activeThumbColor: AppColors.blue,
                      onChanged: saveNotifications,
                    ),
                  ),
                  const Divider(color: Colors.white12, height: 1),
                  settingsOption(
                    icon: Icons.info_outline,
                    title: 'About Application',
                    subtitle: 'Smart Coin Vault app information',
                    onTap: showAppInformation,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Logout button.
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: logout,
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}