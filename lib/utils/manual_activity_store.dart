import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class ManualActivity {
  const ManualActivity({
    required this.id,
    required this.name,
    required this.category,
    required this.start,
    required this.end,
  });

  final String id, name, category;
  final int start, end;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'start': start,
    'end': end,
  };

  factory ManualActivity.fromJson(Map<String, dynamic> json) {
    final activity = ManualActivity(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      start: json['start'] as int,
      end: json['end'] as int,
    );
    if (activity.name.trim().isEmpty ||
        activity.start < 0 ||
        activity.end >= 1440 ||
        activity.end <= activity.start) {
      throw const FormatException('Invalid activity');
    }
    return activity;
  }
}

class ManualActivityStore {
  static String dateKey(DateTime date) =>
      '${date.year}-${date.month}-${date.day}';

  static String key(DateTime date) => 'manual_activities_${dateKey(date)}';

  static Future<List<ManualActivity>> load(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key(date));
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map(
          (item) =>
              ManualActivity.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  static Future<void> save(
    DateTime date,
    List<ManualActivity> activities,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString(
      key(date),
      jsonEncode(activities.map((a) => a.toJson()).toList()),
    );
    if (!saved) throw StateError('Could not save activities');
  }
}
