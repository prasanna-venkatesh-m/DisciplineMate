// lib/view_models/today_view_model.dart
import 'package:flutter/material.dart';
import '../data/repositories/habit_repository.dart';
import '../data/models/activity_model.dart';

class TodayViewModel extends ChangeNotifier {
  final HabitRepository _repository = HabitRepository();

  List<ActivityModel> todayActivities = [];
  Map<String, String> completedStatusMap = {}; // activityId -> 'DONE' / 'MISSED'
  bool isLoading = false;

  int get completedCount => completedStatusMap.values.where((status) => status == 'DONE').length;
  double get progressPercentage => todayActivities.isEmpty ? 0.0 : completedCount / todayActivities.length;

  Future<void> fetchDashboard() async {
    isLoading = true;
    notifyListeners();

    try {
      todayActivities = await _repository.getTodayActivities();
      final todayLogs = await _repository.getLogsForDate(DateTime.now());
      
      completedStatusMap = {
        for (var log in todayLogs) log.activityId: log.status
      };
    } catch (e) {
      debugPrint("Error loading dashboard: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleHabitStatus(String activityId, bool isChecked) async {
    final targetStatus = isChecked ? 'DONE' : 'MISSED';
    
    // Optimistic UI updates state immediately before network verification
    completedStatusMap[activityId] = targetStatus;
    notifyListeners();

    try {
      await _repository.logActivity(activityId, DateTime.now(), targetStatus);
    } catch (e) {
      // Rollback to dashboard verification on server failure
      await fetchDashboard();
    }
  }
}