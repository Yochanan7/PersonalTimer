import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../utils/day_countdown.dart';
import '../widgets/gym_countdown_card.dart';
import '../widgets/daily_activity_card.dart';

class MyDayScreen extends StatefulWidget {
  const MyDayScreen({super.key});

  @override
  State<MyDayScreen> createState() => _MyDayScreenState();
}

class _MyDayScreenState extends State<MyDayScreen> {
  static const green = Color(0xFF306646);

  late Timer _timer;
  DateTime _now = DayCountdown.nepalNow();

  @override
  void initState() {
    super.initState();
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

  String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    return '${hours.toString().padLeft(2, '0')} : '
        '${minutes.toString().padLeft(2, '0')} : '
        '${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final day = DayCountdown(_now);
    final sleeping = day.sleeping;
    final remaining = day.remaining;
    final progress = day.progress;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('My Day'),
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
                  Text(
                    sleeping ? 'NEXT DAY STARTS IN' : 'TIME LEFT IN MY DAY',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatDuration(remaining),
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  const Text(
                    'Hours       Minutes       Seconds',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 32),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 9,
                      color: green,
                      backgroundColor: const Color(0xFFE5E5E5),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${(progress * 100).toStringAsFixed(1)}% passed'),
                      Text(
                        '${((1 - progress) * 100).toStringAsFixed(1)}% left',
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const Divider(),
                  const ListTile(
                    leading: Icon(Icons.wb_sunny_outlined),
                    title: Text('Day starts'),
                    trailing: Text('05:00 AM'),
                  ),
                  const ListTile(
                    leading: Icon(Icons.nightlight_outlined),
                    title: Text('Day ends'),
                    trailing: Text('09:00 PM'),
                  ),
                  const Divider(),
                  const SizedBox(height: 12),
                  GymCountdownCard(now: _now),
                  const SizedBox(height: 16),

                  // Coding: 7 PM to 8 PM.
                  DailyActivityCard(
                    name: 'Coding',
                    icon: Icons.code,
                    startHour: 19,
                    endHour: 20,
                    now: _now,
                  ),
                  const SizedBox(height: 16),

                  // Time for God: 8 PM to 9 PM.
                  DailyActivityCard(
                    name: 'Time for God',
                    icon: Icons.menu_book_outlined,
                    startHour: 20,
                    endHour: 21,
                    now: _now,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
