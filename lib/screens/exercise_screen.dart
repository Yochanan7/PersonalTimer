import '../widgets/gym_countdown_card.dart';
import '../models/nepal_time.dart';

import 'dart:math' as math;
import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({
    required this.name,
    this.remainingExercises = const [],
    super.key,
  });

  final String name;
  final List<String> remainingExercises;

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  static const green = Color(0xFF306646);

  int restDuration = 90;
  int restSeconds = 90;
  int completed = 0;

  Timer? gymTimer;

  @override
  void initState() {
    super.initState();

    gymTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  Widget gymSessionCard() {
    return GymCountdownCard(
      now: DateTime.now().toUtc().add(nepalOffset),
      enableNavigation: false,
    );
  }

  Timer? restTimer;
  DateTime? restEndsAt;

  bool get running => restEndsAt != null;
  bool get finished => completed == 3;

  String get formattedTime {
    final displaySeconds = running ? restSeconds : restDuration;
    final minutes = (displaySeconds ~/ 60).toString().padLeft(2, '0');

    final seconds = (displaySeconds % 60).toString().padLeft(2, '0');

    return '$minutes:$seconds';
  }

  void startRest() {
    if (running || finished) return;

    setState(() {
      restSeconds = restDuration;
      restEndsAt = DateTime.now().add(Duration(seconds: restDuration));
    });

    restTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!mounted || restEndsAt == null) return;

      final remaining = restEndsAt!.difference(DateTime.now()).inMilliseconds;

      if (remaining <= 0) {
        finishRest();
      } else {
        final seconds = (remaining / 1000).ceil();

        if (seconds != restSeconds) {
          setState(() => restSeconds = seconds);
        }
      }
    });
  }

  void finishRest() {
    if (!running) return;

    restTimer?.cancel();

    setState(() {
      completed++;
      restEndsAt = null;
      restSeconds = finished ? 0 : restDuration;
    });

    if (finished && widget.remainingExercises.isNotEmpty) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ExerciseScreen(
            name: widget.remainingExercises.first,
            remainingExercises: widget.remainingExercises.skip(1).toList(),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    gymTimer?.cancel();
    restTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (running) {
      final progress =
          (restEndsAt!.difference(DateTime.now()).inMilliseconds /
                  (restDuration * 1000))
              .clamp(0.0, 1.0)
              .toDouble();

      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          restTimer?.cancel();
          setState(() {
            restEndsAt = null;
            restSeconds = restDuration;
          });
        },
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 240,
                          height: 240,
                          child: CustomPaint(
                            painter: RestClockPainter(progress),
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          formattedTime,
                          style: const TextStyle(
                            fontSize: 76,
                            fontWeight: FontWeight.bold,
                            color: green,
                          ),
                        ),
                        const SizedBox(height: 24),
                        LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          color: green,
                          backgroundColor: const Color(0xFFE8E8E8),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text(widget.name), backgroundColor: Colors.white),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  gymSessionCard(),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Rest duration'),
                      DropdownButton<int>(
                        value: restDuration,
                        items: [5, 30, 45, 60, 90, 120, 150, 180]
                            .map(
                              (n) => DropdownMenuItem<int>(
                                value: n,
                                child: Text('$n seconds'),
                              ),
                            )
                            .toList(),
                        onChanged: running || finished
                            ? null
                            : (value) {
                                if (value == null) return;

                                setState(() {
                                  restDuration = value;
                                  restSeconds = value;
                                });
                              },
                      ),
                    ],
                  ),
                  const Text(
                    'Applies to all three rests',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  for (int i = 0; i < 3; i++)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        i < completed
                            ? Icons.check_circle
                            : i == completed
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: i <= completed ? green : Colors.grey,
                      ),
                      title: Text('Rest ${i + 1}'),
                      trailing: Text(
                        i < completed
                            ? 'Done'
                            : i == completed
                            ? running
                                  ? 'Running'
                                  : 'Ready'
                            : 'Waiting',
                      ),
                    ),
                  const Divider(),
                  const SizedBox(height: 48),
                  Text(
                    finished
                        ? 'EXERCISE COMPLETE'
                        : 'REST ${completed + 1} OF 3',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      letterSpacing: 2,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    finished ? 'DONE' : formattedTime,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.bold,
                      color: green,
                    ),
                  ),
                  const SizedBox(height: 24),
                  LinearProgressIndicator(
                    value: finished ? 0.0 : 1.0,
                    minHeight: 10,
                    color: green,
                    backgroundColor: const Color(0xFFE8E8E8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  const SizedBox(height: 40),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: green,
                      minimumSize: const Size.fromHeight(64),
                    ),
                    onPressed: finished
                        ? () => Navigator.of(context).pop()
                        : running
                        ? null
                        : startRest,
                    child: Text(
                      finished
                          ? 'FINISH EXERCISE'
                          : running
                          ? 'RESTING...'
                          : 'RUN REST ${completed + 1}',
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (running)
                    TextButton(
                      onPressed: finishRest,
                      child: const Text('Skip rest'),
                    ),
                  Text(
                    finished
                        ? 'All three rests completed'
                        : running
                        ? 'Recover before your next set'
                        : 'Finish your set, then press Run Rest',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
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

class RestClockPainter extends CustomPainter {
  const RestClockPainter(this.progress);

  final double progress;
  static const green = Color(0xFF306646);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 8;

    final track = Paint()
      ..color = const Color(0xFFE8E8E8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;

    canvas.drawCircle(center, radius, track);

    final arc = Paint()
      ..color = green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arc,
    );

    for (int i = 0; i < 60; i++) {
      final angle = i * math.pi / 30 - math.pi / 2;
      final outer = radius - 12;
      final inner = outer - (i % 5 == 0 ? 12 : 5);

      canvas.drawLine(
        center + Offset(math.cos(angle), math.sin(angle)) * inner,
        center + Offset(math.cos(angle), math.sin(angle)) * outer,
        Paint()
          ..color = i % 5 == 0 ? green : Colors.black12
          ..strokeWidth = i % 5 == 0 ? 2 : 1,
      );
    }

    final angle = progress * 2 * math.pi - math.pi / 2;

    canvas.drawLine(
      center,
      center + Offset(math.cos(angle), math.sin(angle)) * (radius - 30),
      Paint()
        ..color = green
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(center, 5, Paint()..color = green);
  }

  @override
  bool shouldRepaint(RestClockPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
