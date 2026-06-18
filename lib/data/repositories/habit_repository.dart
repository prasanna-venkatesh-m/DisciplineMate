// lib/data/repositories/habit_repository.dart
import 'package:discipline_mate/helpers/local_storage_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/activity_model.dart';

class HabitRepository {
  final SupabaseClient _supabase = Supabase.instance.client;
  final LocalStorageService _storage = LocalStorageService.instance;

  String _cachedUserId = '';
  String get currentUserId => _cachedUserId;
  bool get isAuthenticated => _cachedUserId.isNotEmpty;

  // 2. Load the disk data into memory right at boot
  Future<void> initSession() async {
    _cachedUserId = await LocalStorageService.instance.getUserId() ?? '';
  }

  // --- Auth API ---
  Future<void> signUp({
    required String mobileNumber,
    required String password,
    required String fullName,
  }) async {
    try {
      // 1. Check if the mobile number already exists to prevent unhandled DB exceptions
      final existingUser = await _supabase
          .from('users')
          .select('id')
          .eq('mobile_number', mobileNumber)
          .maybeSingle();

      if (existingUser != null) {
        throw Exception('A user with this mobile number already exists.');
      }

      // 2. Insert the new user into your custom table
      // WARNING: In production, 'password' should be a hashed string, not plain text!
      await _supabase.from('users').insert({
        'name': fullName,
        'mobile_number': mobileNumber,
        'password': password,
      });

      print('Sign up successful!');
    } catch (e) {
      print('Sign up failed: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> signIn({
    required String mobileNumber,
    required String password,
  }) async {
    try {
      // Fetch the user matching the mobile number
      final Map<String, dynamic>? user = await _supabase
          .from('users')
          .select()
          .eq('mobile_number', mobileNumber)
          .maybeSingle(); // Safely returns null if no rows match

      if (user == null) {
        throw Exception('No user found with this mobile number.');
      }

      // Check if the account is active
      if (user['is_active'] == false) {
        throw Exception('This account has been deactivated.');
      }

      // Validate password (If hashed, you'd verify the hash here)
      if (user['password'] == password) {
        print('Sign in successful! User ID: ${user['id']}');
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

  Future<void> signOut() async {
    await _storage.clearSession();
    print('Logged out from local storage.');
  }

  // --- Habits Logic (Unchanged architectural calls) ---
  Future<List<ActivityModel>> getTodayActivities() async {
    final int weekday = DateTime.now().weekday;
    final List<dynamic> response = await _supabase
        .from('activities')
        .select()
        .eq('user_id', currentUserId)
        .contains('days_of_week', [weekday]);
    return response.map((json) => ActivityModel.fromJson(json)).toList();
  }

  Future<void> logActivity(
    String activityId,
    DateTime date,
    String status,
  ) async {
    final log = LogModel(
      userId: currentUserId,
      activityId: activityId,
      logDate: date,
      status: status,
    );
    await _supabase
        .from('daily_logs')
        .upsert(log.toJson(), onConflict: 'user_id,activity_id,log_date');
  }

  Future<void> createActivity(
    String name,
    String category,
    List<int> days,
  ) async {
    final activity = ActivityModel(
      id: '',
      userId: currentUserId,
      activityName: name,
      category: category,
      daysOfWeek: days,
    );
    await _supabase.from('activities').insert(activity.toJson());
  }

  Future<List<LogModel>> getLogsForDate(DateTime date) async {
    final dateString =
        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

    final List<dynamic> response = await _supabase
        .from('daily_logs')
        .select()
        .eq('user_id', currentUserId)
        .eq('log_date', dateString);

    return response.map((json) => LogModel.fromJson(json)).toList();
  }
}
