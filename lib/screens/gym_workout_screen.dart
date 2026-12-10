import 'chest_screen.dart';

import 'dart:async';

import '../utils/day_countdown.dart';
import '../widgets/gym_countdown_card.dart';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class GymWorkoutScreen extends StatefulWidget {
  const GymWorkoutScreen({required this.title, super.key});

  final String title;

  @override
  State<GymWorkoutScreen> createState() => _GymWorkoutScreenState();
}

class _GymWorkoutScreenState extends State<GymWorkoutScreen> {
  DateTime now = DayCountdown.nepalNow();
  late Timer timer;

  String get title => widget.title;

  // Refresh the countdown every second.
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => now = DayCountdown.nepalNow());
      }
    });
  }

  // Stop the timer when leaving this screen.
  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text(title), backgroundColor: Colors.white),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GymCountdownCard(now: now, enableNavigation: false),
                  const SizedBox(height: 24),
                  for (final muscle in title.split(' & ')) ...[
                    GestureDetector(
                      onTap: muscle == 'Chest'
                          ? () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const ChestScreen(),
                              ),
                            )
                          : null,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFDADADA)),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    muscle,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Icon(
                                  muscle == 'Chest'
                                      ? Icons.chevron_right
                                      : Icons.fitness_center,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Exercises to be configured',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
