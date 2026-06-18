class ActivityModel {
  final String id;
  final String userId;
  final String activityName;
  final String category;
  final List<int> daysOfWeek;

  ActivityModel({
    required this.id,
    required this.userId,
    required this.activityName,
    required this.category,
    required this.daysOfWeek,
  });

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      activityName: json['activity_name'] as String,
      category: json['category'] as String,
      daysOfWeek: List<int>.from(json['days_of_week']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'activity_name': activityName,
      'category': category,
      'days_of_week': daysOfWeek,
      if (userId.isNotEmpty) 'user_id': userId,
    };
  }
}

class LogModel {
  final String? id;
  final String userId;
  final String activityId;
  final DateTime logDate;
  final String status; // 'DONE', 'MISSED', 'SKIPPED'

  LogModel({
    this.id,
    required this.userId,
    required this.activityId,
    required this.logDate,
    required this.status,
  });

  factory LogModel.fromJson(Map<String, dynamic> json) {
    return LogModel(
      id: json['id'] as String?,
      userId: json['user_id'] as String,
      activityId: json['activity_id'] as String,
      logDate: DateTime.parse(json['log_date'] as String),
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'activity_id': activityId,
      'log_date': "${logDate.year}-${logDate.month.toString().padLeft(2, '0')}-${logDate.day.toString().padLeft(2, '0')}",
      'status': status,
    };
  }
}