// lib/view_models/add_activity_view_model.dart
import 'package:flutter/material.dart';
import '../data/repositories/habit_repository.dart';

class AddActivityViewModel extends ChangeNotifier {
  final HabitRepository _repository;
  bool isLoading = false;

  final List<int> selectedDays = [];
  String selectedCategory = 'Health';

  final List<String> categories = ['Health', 'Mind', 'Fitness', 'Work', 'Leisure'];

  AddActivityViewModel(this._repository);

  void toggleDay(int weekdayIndex) {
    if (selectedDays.contains(weekdayIndex)) {
      selectedDays.remove(weekdayIndex);
    } else {
      selectedDays.add(weekdayIndex);
    }
    notifyListeners();
  }

  void setCategory(String category) {
    selectedCategory = category;
    notifyListeners();
  }

  Future<void> saveActivity(String name) async {
    if (name.trim().isEmpty || selectedDays.isEmpty) {
      throw Exception("Please specify a title and select at least one tracking day!");
    }
    isLoading = true;
    notifyListeners();

    try {
      await _repository.createActivity(name.trim(), selectedCategory, selectedDays);
      // Clean values post save
      selectedDays.clear();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}