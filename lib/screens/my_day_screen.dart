import '../widgets/day_timeline.dart';

import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/day_countdown.dart';

class MyDayScreen extends StatefulWidget {
  const MyDayScreen({super.key});

  @override
  State<MyDayScreen> createState() => _MyDayScreenState();
}

class _MyDayScreenState extends State<MyDayScreen> {
  static const green = Color(0xFF306646);

  bool _expanded = false;

  int _startMinutes = 300;
  int _endMinutes = 1260;
  bool _savingWindow = false;
  bool _windowLoaded = false;

  Future<void> loadDayWindow() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final parts = prefs.getString('daily_window')?.split('|') ?? [];

      if (!mounted) return;

      if (parts.length == 2) {
        final start = int.tryParse(parts[0]);
        final end = int.tryParse(parts[1]);

        if (start != null &&
            end != null &&
            start >= 0 &&
            end < 1440 &&
            start < end) {
          setState(() {
            _startMinutes = start;
            _endMinutes = end;
          });
        }
      }
    } catch (_) {
      // Keep default timings if storage is unavailable.
    } finally {
      if (mounted) {
        setState(() => _windowLoaded = true);
      }
    }
  }

  String windowTime(int minutes) {
    final hour = minutes ~/ 60;
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final m = (minutes % 60).toString().padLeft(2, '0');

    return '${h.toString().padLeft(2, '0')}:$m '
        '${hour >= 12 ? 'PM' : 'AM'}';
  }

  String get windowDuration {
    final minutes = _endMinutes - _startMinutes;
    final hours = minutes ~/ 60;
    final remainder = minutes % 60;

    return remainder == 0 ? '${hours}h' : '${hours}h ${remainder}m';
  }

  Future<void> editDayWindow(bool editingStart) async {
    if (_savingWindow || !_windowLoaded) return;

    final current = editingStart ? _startMinutes : _endMinutes;

    final selected = await showTimePicker(
      context: context,
      helpText: editingStart ? 'EDIT DAY START' : 'EDIT DAY END',
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );

    if (selected == null || !mounted) return;

    final minutes = selected.hour * 60 + selected.minute;
    final start = editingStart ? minutes : _startMinutes;
    final end = editingStart ? _endMinutes : minutes;

    if (start >= end) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Day end must be later than day start.')),
      );
      return;
    }

    setState(() => _savingWindow = true);

    try {
      final prefs = await SharedPreferences.getInstance();

      final saved = await prefs.setString('daily_window', '$start|$end');

      if (!saved) throw StateError('Save failed');
      if (!mounted) return;

      setState(() {
        _startMinutes = start;
        _endMinutes = end;
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save daily timings.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _savingWindow = false);
      }
    }
  }

  Widget windowControl(bool isStart) {
    final icon = Icon(
      isStart ? Icons.wb_sunny_outlined : Icons.nightlight_outlined,
      size: 16,
      color: Colors.grey,
    );

    final label = Text(
      windowTime(isStart ? _startMinutes : _endMinutes),
      style: const TextStyle(fontSize: 11),
    );

    return Tooltip(
      message: isStart ? 'Edit day start' : 'Edit day end',
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => editDayWindow(isStart),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isStart) ...[
                icon,
                const SizedBox(width: 6),
                label,
              ] else ...[
                label,
                const SizedBox(width: 6),
                icon,
              ],
            ],
          ),
        ),
      ),
    );
  }

  late Timer _timer;
  DateTime _now = DayCountdown.nepalNow();

  @override
  void initState() {
    super.initState();
    loadDayWindow();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DayCountdown.nepalNow());
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String formatCurrentTime() {
    final hour = _now.hour % 12 == 0 ? 12 : _now.hour % 12;
    final minute = _now.minute.toString().padLeft(2, '0');
    final second = _now.second.toString().padLeft(2, '0');
    final period = _now.hour >= 12 ? 'PM' : 'AM';
    return '${hour.toString().padLeft(2, '0')}:$minute:$second $period';
  }

  String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    return '${hours.toString().padLeft(2, '0')} : '
        '${minutes.toString().padLeft(2, '0')} : '
        '${seconds.toString().padLeft(2, '0')}';
  }

  Widget timeCard({
    required String label,
    required Duration duration,
    required double progress,
    required IconData icon,
    required bool remaining,
    required String subtitle,
  }) {
    final color = remaining ? green : const Color(0xFF666666);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: remaining ? const Color(0xFFF0F6F1) : const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 22, color: color),
              const Spacer(),
              Text(
                '${(progress * 100).toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w500,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatDuration(duration).replaceAll(' ', ''),
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: color,
                  letterSpacing: -1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              color: color,
              backgroundColor: remaining
                  ? const Color(0xFFD8E5DA)
                  : const Color(0xFFDDDDDD),
            ),
          ),
          const SizedBox(height: 10),
          Text(subtitle, style: TextStyle(fontSize: 11, color: color)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final day = DayCountdown(
      _now,
      startMinutes: _startMinutes,
      endMinutes: _endMinutes,
    );

    final sleeping = day.sleeping;
    final remaining = day.remaining;

    final totalSeconds = day.end.difference(day.start).inSeconds;

    final elapsedSeconds = _now
        .difference(day.start)
        .inSeconds
        .clamp(0, totalSeconds)
        .toInt();

    final elapsed = Duration(seconds: elapsedSeconds);
    final elapsedProgress = elapsedSeconds / totalSeconds;

    final timeLeft = Duration(seconds: totalSeconds - elapsedSeconds);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('My Day'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Text(
                formatCurrentTime(),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ],

        backgroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE5E5E5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Day overview',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '$windowDuration daily window',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              child: timeCard(
                                label: 'TIME SPENT',
                                duration: elapsed,
                                progress: elapsedProgress,
                                icon: Icons.history,
                                remaining: false,
                                subtitle: 'Elapsed today',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: timeCard(
                                label: 'TIME LEFT',
                                duration: timeLeft,
                                progress: 1 - elapsedProgress,
                                icon: Icons.timer_outlined,
                                remaining: true,
                                subtitle: 'Remaining today',
                              ),
                            ),
                          ],
                        ),

                        if (sleeping) ...[
                          const SizedBox(height: 16),
                          const Divider(),
                          const Text(
                            'NEXT DAY STARTS IN',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            formatDuration(remaining),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],

                        const SizedBox(height: 20),

                        InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => setState(() => _expanded = !_expanded),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  windowControl(true),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: LayoutBuilder(
                                      builder: (context, constraints) {
                                        final width = constraints.maxWidth;

                                        return SizedBox(
                                          height: 12,
                                          child: Stack(
                                            alignment: Alignment.centerLeft,
                                            children: [
                                              Container(
                                                height: 2,
                                                color: const Color(0xFFE0E0E0),
                                              ),
                                              Positioned(
                                                left:
                                                    (width - 10) *
                                                    elapsedProgress,
                                                child: Container(
                                                  width: 10,
                                                  height: 10,
                                                  decoration:
                                                      const BoxDecoration(
                                                        color: green,
                                                        shape: BoxShape.circle,
                                                      ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  windowControl(false),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Icon(
                                _expanded
                                    ? Icons.expand_less
                                    : Icons.expand_more,
                                color: Colors.grey,
                                size: 20,
                              ),
                            ],
                          ),
                        ),

                        if (_expanded) ...[
                          const Divider(),
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Day starts'),
                            trailing: Text(windowTime(_startMinutes)),
                          ),
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Day ends'),
                            trailing: Text(windowTime(_endMinutes)),
                          ),
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Total available time'),
                            trailing: Text(windowDuration),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  DayTimeline(now: _now),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
