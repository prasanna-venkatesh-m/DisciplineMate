// lib/presentation/screens/today_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../view_models/today_view_model.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TodayViewModel>().fetchDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TodayViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('DisciplineMate')),
      body: viewModel.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Progress Card Widget
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Text(
                            "Today's Progress: ${viewModel.completedCount}/${viewModel.todayActivities.length}",
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          LinearProgressIndicator(value: viewModel.progressPercentage),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text("Today's Commitments", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  // Habit List
                  Expanded(
                    child: viewModel.todayActivities.isEmpty
                        ? const Center(child: Text("No tasks scheduled for today! Rest up."))
                        : ListView.builder(
                            itemCount: viewModel.todayActivities.length,
                            itemBuilder: (context, index) {
                              final habit = viewModel.todayActivities[index];
                              final isDone = viewModel.completedStatusMap[habit.id] == 'DONE';

                              return CheckboxListTile(
                                title: Text(habit.activityName),
                                subtitle: Text(habit.category),
                                value: isDone,
                                onChanged: (bool? val) {
                                  viewModel.toggleHabitStatus(habit.id, val ?? false);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}