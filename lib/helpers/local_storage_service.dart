import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LocalStorageService {
  // Singleton pattern to ensure only one instance of storage is used across the app
  LocalStorageService._privateConstructor();
  static final LocalStorageService instance = LocalStorageService._privateConstructor();

  final _secureStorage = const FlutterSecureStorage();

  // Storage Keys
  static const String _userIdKey = 'saved_user_id';
  static const String _isLoggedInKey = 'is_logged_in';

  /// Save User ID after successful login
  Future<void> saveUserId(String userId) async {
    await _secureStorage.write(key: _userIdKey, value: userId);
    await _secureStorage.write(key: _isLoggedInKey, value: 'true');
  }

  /// Read the saved User ID
  Future<String?> getUserId() async {
    return await _secureStorage.read(key: _userIdKey);
  }

  /// Check if a valid session exists
  Future<bool> hasActiveSession() async {
    String? status = await _secureStorage.read(key: _isLoggedInKey);
    return status == 'true';
  }

  /// Clear all data on Sign Out
  Future<void> clearSession() async {
    await _secureStorage.delete(key: _userIdKey);
    await _secureStorage.delete(key: _isLoggedInKey);
  }
}