import '../screens/gym_screen.dart';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'gym_settings_dialog.dart';

class GymCountdownCard extends StatefulWidget {
  const GymCountdownCard({
    super.key,
    required this.now,
    this.enableNavigation = true,
  });

  final bool enableNavigation;

  final DateTime now;

  @override
  State<GymCountdownCard> createState() => _GymCountdownCardState();
}

class _GymCountdownCardState extends State<GymCountdownCard> {
  DateTime get now => widget.now;

  int startMinutes = 900;
  int durationMinutes = 90;
  String? sessionDate;
  bool saving = false;

  String get today => '${now.year}-${now.month}-${now.day}';

  @override
  void initState() {
    super.initState();
    loadSchedule();
  }

  Future<void> loadSchedule() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('gym_session');

    if (!mounted || saved == null) return;

    final parts = saved.split('|');
    if (parts.length != 3 || parts[0] != today) return;

    final start = int.tryParse(parts[1]);
    final duration = int.tryParse(parts[2]);

    if (start == null ||
        duration == null ||
        start < 300 ||
        duration < 30 ||
        duration > 180 ||
        start + duration > 1260) {
      return;
    }

    setState(() {
      sessionDate = parts[0];
      startMinutes = start;
      durationMinutes = duration;
    });
  }

  String formatTime(int minutes) {
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;

    return '${displayHour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')} $period';
  }

  Future<void> editSchedule() async {
    final date = today;

    final result = await showDialog<(int, int)>(
      context: context,
      builder: (_) => GymSettingsDialog(
        startMinutes: sessionDate == today ? startMinutes : 900,
        durationMinutes: sessionDate == today ? durationMinutes : 90,
      ),
    );

    if (result == null || !mounted || date != today) return;

    setState(() => saving = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setString(
        'gym_session',
        '$date|${result.$1}|${result.$2}',
      );

      if (!saved) throw StateError('Save failed');

      if (!mounted) return;

      setState(() {
        sessionDate = date;
        startMinutes = result.$1;
        durationMinutes = result.$2;
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save gym timing.')),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  static const green = Color(0xFF306646);

  String formatDuration(Duration duration) {
    final total = (duration.inMilliseconds / 1000).ceil();
    final hours = total ~/ 3600;
    final minutes = (total ~/ 60) % 60;
    final seconds = total % 60;

    return '${hours.toString().padLeft(2, '0')}h '
        '${minutes.toString().padLeft(2, '0')}m '
        '${seconds.toString().padLeft(2, '0')}s';
  }

  @override
  Widget build(BuildContext context) {
    final effectiveStart = sessionDate == today ? startMinutes : 900;

    final effectiveDuration = sessionDate == today ? durationMinutes : 90;

    final start = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).add(Duration(minutes: effectiveStart));

    final end = start.add(Duration(minutes: effectiveDuration));

    final ongoing = !now.isBefore(start) && now.isBefore(end);

    final finished = !now.isBefore(end);

    final nextStart = finished
        ? DateTime.utc(now.year, now.month, now.day + 1, 15)
        : start;

    final remaining = ongoing ? end.difference(now) : nextStart.difference(now);

    final elapsed = ongoing ? now.difference(start) : Duration.zero;

    final progress =
        (elapsed.inMilliseconds / end.difference(start).inMilliseconds)
            .clamp(0.0, 1.0)
            .toDouble();

    return GestureDetector(
      onTap: () =>
          Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => const GymScreen())),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: ongoing ? const Color(0xFFF0F8F2) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: ongoing ? green : const Color(0xFFDADADA)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: ongoing
                        ? const Color(0xFFDCEEE0)
                        : const Color(0xFFF2F2F2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.fitness_center,
                    color: ongoing ? green : Colors.black,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Gym',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        finished
                            ? 'Tomorrow, 03:00 PM'
                            : '${formatTime(effectiveStart)} - '
                                  '${formatTime(effectiveStart + effectiveDuration)}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (ongoing)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCEEE0),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Ongoing',
                      style: TextStyle(color: green, fontSize: 12),
                    ),
                  ),
                IconButton(
                  tooltip: 'Edit gym timing',
                  onPressed: saving ? null : editSchedule,
                  icon: Icon(
                    Icons.settings_outlined,
                    color: ongoing ? green : Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              ongoing
                  ? 'SESSION ENDS IN'
                  : finished
                  ? 'NEXT SESSION IN'
                  : 'GYM STARTS IN',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatDuration(remaining),
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: ongoing ? green : Colors.black,
                ),
              ),
            ),
            if (ongoing) ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  color: green,
                  backgroundColor: const Color(0xFFDCEEE0),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${elapsed.inMinutes} min elapsed',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  Text(
                    '${(progress * 100).toStringAsFixed(1)}% complete',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
