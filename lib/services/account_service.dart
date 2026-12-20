
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// Manages separate data for each Smart Coin Vault user.
class AccountService {
  static const String _accountsKey = 'scv_accounts';
  static const String _activeEmailKey = 'scv_active_user_email';

  // Creates a unique storage prefix for each email address.
  static String _getUserPrefix(String email) {
    String encodedEmail = base64Url
        .encode(utf8.encode(email.trim().toLowerCase()))
        .replaceAll('=', '');

    return 'scv_user_${encodedEmail}_';
  }

  // Gets the storage key for the currently logged-in user.
  static Future<String?> _getStorageKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_activeEmailKey);

    if (email == null) return null;

    return '${_getUserPrefix(email)}$key';
  }

  // Registers a new user account.
  static Future<bool> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final normalizedEmail = email.trim().toLowerCase();

    // Load all existing accounts.
    final savedAccounts = prefs.getString(_accountsKey);
    Map<String, dynamic> accounts = {};

    if (savedAccounts != null) {
      accounts = jsonDecode(savedAccounts);
    }

    // Do not allow the same email to register twice.
    if (accounts.containsKey(normalizedEmail)) {
      return false;
    }

    // Save the new account details.
    accounts[normalizedEmail] = {
      'name': name.trim(),
      'password': password,
    };

    await prefs.setString(_accountsKey, jsonEncode(accounts));

    // Create separate storage for this user.
    final prefix = _getUserPrefix(normalizedEmail);

    await prefs.setString('${prefix}user_name', name.trim());

    // Save the email so Settings can display it.
    await prefs.setString('${prefix}user_email', normalizedEmail);

    // Start with zero coins.
    await prefs.setString(
      '${prefix}coin_counts',
      jsonEncode({
        '1': 0,
        '2': 0,
        '5': 0,
        '10': 0,
      }),
    );

    // Set the default savings target.
    await prefs.setDouble('${prefix}target_amount', 37500);

    // Start with an empty transaction history.
    await prefs.setString('${prefix}transactions', '[]');

    // Set default application settings.
    await prefs.setBool('${prefix}notifications_enabled', true);
    await prefs.setBool('${prefix}device_connected', false);

    return true;
  }

  // Logs in an existing user.
  static Future<bool> loginUser({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final normalizedEmail = email.trim().toLowerCase();

    final savedAccounts = prefs.getString(_accountsKey);
    Map<String, dynamic> accounts = {};

    if (savedAccounts != null) {
      accounts = jsonDecode(savedAccounts);
    }

    // Check the new account storage.
    if (accounts.containsKey(normalizedEmail)) {
      final account = accounts[normalizedEmail];

      if (account['password'] != password) {
        return false;
      }

      // Set this account as the active user.
      await prefs.setString(_activeEmailKey, normalizedEmail);

      // Make sure the email is available in user settings.
      final prefix = _getUserPrefix(normalizedEmail);
      await prefs.setString('${prefix}user_email', normalizedEmail);

      return true;
    }

    // Support accounts created using the previous app version.
    final oldEmail = prefs.getString('user_email');
    final oldPassword = prefs.getString('user_password');

    if (oldEmail?.trim().toLowerCase() == normalizedEmail &&
        oldPassword == password) {
      final oldName = prefs.getString('user_name') ?? 'User';

      // Add the old account to the new account storage.
      accounts[normalizedEmail] = {
        'name': oldName,
        'password': password,
      };

      await prefs.setString(_accountsKey, jsonEncode(accounts));

      // Move old data into separate user storage.
      final prefix = _getUserPrefix(normalizedEmail);
      await _migrateOldData(prefs, prefix);

      await prefs.setString('${prefix}user_email', normalizedEmail);
      await prefs.setString(_activeEmailKey, normalizedEmail);

      return true;
    }

    return false;
  }

  // Moves previously saved information into the user's storage.
  static Future<void> _migrateOldData(
      SharedPreferences prefs,
      String prefix,
      ) async {
    final oldStringKeys = [
      'user_name',
      'user_email',
      'user_password',
      'coin_counts',
      'transactions',
      'profile_image',
      'vault_pin',
    ];

    for (final key in oldStringKeys) {
      final value = prefs.getString(key);

      if (value != null) {
        await prefs.setString('$prefix$key', value);
      }
    }

    final oldTarget = prefs.getDouble('target_amount');

    if (oldTarget != null) {
      await prefs.setDouble('${prefix}target_amount', oldTarget);
    }

    final oldNotifications = prefs.getBool('notifications_enabled');

    if (oldNotifications != null) {
      await prefs.setBool(
        '${prefix}notifications_enabled',
        oldNotifications,
      );
    }

    final oldDevice = prefs.getBool('device_connected');

    if (oldDevice != null) {
      await prefs.setBool('${prefix}device_connected', oldDevice);
    }
  }

  // Reads text information belonging to the active user.
  static Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final storageKey = await _getStorageKey(key);

    if (storageKey == null) return null;

    return prefs.getString(storageKey);
  }

  // Saves text information for the active user.
  static Future<bool> setString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    final storageKey = await _getStorageKey(key);

    if (storageKey == null) return false;

    return prefs.setString(storageKey, value);
  }

  // Reads a number belonging to the active user.
  static Future<double?> getDouble(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final storageKey = await _getStorageKey(key);

    if (storageKey == null) return null;

    return prefs.getDouble(storageKey);
  }

  // Saves a number for the active user.
  static Future<bool> setDouble(String key, double value) async {
    final prefs = await SharedPreferences.getInstance();
    final storageKey = await _getStorageKey(key);

    if (storageKey == null) return false;

    return prefs.setDouble(storageKey, value);
  }

  // Reads a true/false setting for the active user.
  static Future<bool?> getBool(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final storageKey = await _getStorageKey(key);

    if (storageKey == null) return null;

    return prefs.getBool(storageKey);
  }

  // Saves a true/false setting for the active user.
  static Future<bool> setBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    final storageKey = await _getStorageKey(key);

    if (storageKey == null) return false;

    return prefs.setBool(storageKey, value);
  }

  // Gets the email of the currently logged-in user.
  static Future<String?> getActiveEmail() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(_activeEmailKey);
  }

  // Logs out without deleting saved account information.
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_activeEmailKey);
  }
}
