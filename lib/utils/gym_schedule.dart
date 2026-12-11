import 'package:shared_preferences/shared_preferences.dart';

class GymSchedule {
  static String dateKey(DateTime date) =>
      '${date.year}-${date.month}-${date.day}';

  static String storageKey(DateTime date) => 'gym_session_${dateKey(date)}';

  static (int, int)? parse(String? value, DateTime date) {
    final parts = value?.split('|') ?? [];
    if (parts.length != 3 || parts[0] != dateKey(date)) {
      return null;
    }

    final start = int.tryParse(parts[1]);
    final duration = int.tryParse(parts[2]);

    if (start == null ||
        duration == null ||
        start < 300 ||
        duration < 30 ||
        duration > 180 ||
        start + duration > 1260) {
      return null;
    }

    return (start, duration);
  }

  static Future<(int, int)?> load(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();

    return parse(prefs.getString(storageKey(date)), date) ??
        parse(prefs.getString('gym_session'), date);
  }

  static Future<void> save(DateTime date, int start, int duration) async {
    final value = '${dateKey(date)}|$start|$duration';

    if (parse(value, date) == null) {
      throw ArgumentError('Invalid gym schedule');
    }

    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString(storageKey(date), value);

    if (!saved) {
      throw StateError('Could not save gym schedule');
    }
  }
}
