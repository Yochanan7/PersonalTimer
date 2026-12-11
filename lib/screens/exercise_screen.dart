import 'dart:math' as math;

import '../widgets/gym_countdown_card.dart';
import '../models/nepal_time.dart';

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
  bool paused = false;
  bool focusMode = false;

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

  String get formattedTime {
    final displaySeconds = restSeconds;
    final minutes = (displaySeconds ~/ 60).toString().padLeft(2, '0');

    final seconds = (displaySeconds % 60).toString().padLeft(2, '0');

    return '$minutes:$seconds';
  }

  void startRest() {
    if (running) return;

    restTimer?.cancel();

    setState(() {
      paused = false;
      focusMode = true;
      if (restSeconds <= 0) {
        restSeconds = restDuration;
      }
      restEndsAt = DateTime.now().add(Duration(seconds: restSeconds));
    });

    restTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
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

  void pauseRest() {
    if (!running) return;

    final remaining = restEndsAt!.difference(DateTime.now()).inMilliseconds;

    if (remaining <= 0) {
      finishRest();
      return;
    }

    restTimer?.cancel();

    setState(() {
      restSeconds = (remaining / 1000).ceil();
      restEndsAt = null;
      paused = true;
    });
  }

  void finishRest() {
    restTimer?.cancel();

    setState(() {
      restEndsAt = null;
      restSeconds = 0;
      paused = false;
    });
  }

  void nextExercise() {
    if (widget.remainingExercises.isEmpty) {
      Navigator.of(context).pop();
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ExerciseScreen(
          name: widget.remainingExercises.first,
          remainingExercises: widget.remainingExercises.skip(1).toList(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    gymTimer?.cancel();
    restTimer?.cancel();
    super.dispose();
  }

  Widget minimalistTimer() {
    final remaining = restSeconds.clamp(0, restDuration).toDouble();

    final progress = restDuration > 0
        ? (1.0 - remaining / restDuration).clamp(0.0, 1.0).toDouble()
        : 0.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: running ? pauseRest : startRest,
      onLongPress: finishRest,
      onDoubleTap: running || paused ? null : nextExercise,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 240,
            height: 240,
            child: CustomPaint(painter: RestClockPainter(progress)),
          ),
          const SizedBox(height: 32),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              formattedTime,
              style: const TextStyle(
                fontSize: 76,
                fontWeight: FontWeight.bold,
                color: green,
              ),
            ),
          ),
          const SizedBox(height: 24),
          ExerciseReadinessBar(progress: progress, remainingSeconds: remaining),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (focusMode) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) {
            if (running) pauseRest();
            setState(() {
              focusMode = false;
              paused = false;
              restSeconds = restDuration;
            });
          }
        },
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: running ? null : startRest,
                    child: minimalistTimer(),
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
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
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
                        onChanged: paused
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
                  const SizedBox(height: 40),
                  minimalistTimer(),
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

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFFE8E8E8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..color = green
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    for (int i = 0; i < 60; i++) {
      final angle = i * math.pi / 30 - math.pi / 2;
      final outer = radius - 12;
      final inner = outer - (i % 5 == 0 ? 12 : 5);
      final direction = Offset(math.cos(angle), math.sin(angle));

      canvas.drawLine(
        center + direction * inner,
        center + direction * outer,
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

class ExerciseReadinessBar extends StatelessWidget {
  const ExerciseReadinessBar({
    super.key,
    required this.progress,
    required this.remainingSeconds,
  });

  final double progress;
  final double remainingSeconds;

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF30674F);

    final color = remainingSeconds <= 0
        ? green
        : remainingSeconds <= 5
        ? const Color(0xFFDC2626)
        : remainingSeconds <= 15
        ? const Color(0xFFD97706)
        : green;

    return SizedBox(
      height: 34,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(32, (index) {
          final height = 8.0 + math.pow(index / 31, 3).toDouble() * 26;

          final fill = (progress * 32 - index).clamp(0.0, 1.0).toDouble();

          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: index == 31 ? 0 : 2),
              child: Container(
                height: height,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: fill,
                    heightFactor: 1,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 100),
                      color: color,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
