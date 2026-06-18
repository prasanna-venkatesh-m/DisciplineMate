import 'package:discipline_mate/helpers/local_storage_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CustomAuthService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final LocalStorageService _storage = LocalStorageService.instance;

  /// --- CHECK STATUS ---
  Future<bool> isLoggedIn() async {
    return await _storage.hasActiveSession();
  }

  /// --- SIGN UP ---
  Future<void> signUp({
    required String mobileNumber,
    required String password,
    required String fullName,
  }) async {
    try {
      final existingUser = await _supabase
          .from('users')
          .select('id')
          .eq('mobile_number', mobileNumber)
          .maybeSingle();

      if (existingUser != null) {
        throw Exception('A user with this mobile number already exists.');
      }

      await _supabase.from('users').insert({
        'name': fullName,
        'mobile_number': mobileNumber,
        'password': password,
      });
    } catch (e) {
      print('Sign up failed: $e');
      rethrow;
    }
  }

  /// --- SIGN IN ---
  Future<Map<String, dynamic>?> signIn({
    required String mobileNumber,
    required String password,
  }) async {
    try {
      final Map<String, dynamic>? user = await _supabase
          .from('users')
          .select()
          .eq('mobile_number', mobileNumber)
          .maybeSingle();

      if (user == null) {
        throw Exception('No user found with this mobile number.');
      }

      if (user['is_active'] == false) {
        throw Exception('This account has been deactivated.');
      }

      if (user['password'] == password) {
        // 🔥 Use your isolated storage service here
        await _storage.saveUserId(user['id'].toString());
        return user;
      } else {
        throw Exception('Incorrect password.');
      }
    } catch (e) {
      print('Sign in failed: $e');
      rethrow;
    }
  }

  /// --- SIGN OUT ---
  Future<void> signOut() async {
    try {
      // 🔥 Clear the session locally using the service
      await _storage.clearSession();
    } catch (e) {
      print('Error during sign out: $e');
      rethrow;
    }
  }
}