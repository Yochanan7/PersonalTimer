import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({
    required this.name,
    this.remainingExercises = const [],
    super.key,
  });

  final List<String> remainingExercises;

  final String name;

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  static const green = Color(0xFF306646);

  // Store weight and repetitions for each set.
  final weights = List.generate(3, (_) => TextEditingController());

  final reps = List.generate(3, (_) => TextEditingController());

  final pageController = PageController();
  int currentPage = 0;

  void goToPage(int page) {
    if (!mounted || !pageController.hasClients) return;

    pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  int completed = 0;
  bool saving = false;
  bool loadingHistory = true;
  bool historyError = false;
  List<Map<String, dynamic>> previousSets = [];

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  // Retrieve the most recent previous workout.
  Future<void> loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final records = prefs.getStringList(historyKey) ?? [];

      final history = records
          .map((record) {
            return Map<String, dynamic>.from(jsonDecode(record));
          })
          .where((record) {
            return record['workoutId'] != workoutId;
          })
          .toList();

      if (!mounted) return;

      setState(() {
        if (history.isNotEmpty) {
          final lastId = history.last['workoutId'];

          previousSets = history.where((record) {
            return record['workoutId'] == lastId;
          }).toList();
        }
        loadingHistory = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loadingHistory = false;
        historyError = true;
      });
    }
  }

  final workoutId = DateTime.now().microsecondsSinceEpoch.toString();

  String get historyKey => 'exercise_history_${widget.name}';

  // Save each completed set permanently.
  Future<void> saveSet(int index, double weight, int repetitions) async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(historyKey) ?? [];

    history.add(
      jsonEncode({
        'workoutId': workoutId,
        'date': DateTime.now().toIso8601String(),
        'set': index + 1,
        'weight': weight,
        'reps': repetitions,
      }),
    );

    final saved = await prefs.setStringList(historyKey, history);

    if (!saved) {
      throw Exception('Unable to save workout');
    }
  }

  Timer? restTimer;
  DateTime? restEndsAt;
  int restSeconds = 0;
  int restDuration = 90;

  // Start a 90-second rest.
  void startRest() {
    restTimer?.cancel();
    restEndsAt = DateTime.now().add(Duration(seconds: restDuration));

    setState(() => restSeconds = restDuration);
    goToPage(completed * 2 - 1);

    restTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;

      final milliseconds = restEndsAt!
          .difference(DateTime.now())
          .inMilliseconds;

      if (milliseconds <= 0) {
        skipRest();
      } else {
        setState(() {
          restSeconds = (milliseconds / 1000).ceil();
        });
      }
    });
  }

  // Finish or skip the rest.
  void skipRest() {
    restTimer?.cancel();
    setState(() {
      restSeconds = 0;
      restEndsAt = null;
    });
    if (completed == 3) {
      if (widget.remainingExercises.isNotEmpty) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => ExerciseScreen(
              name: widget.remainingExercises.first,
              remainingExercises: widget.remainingExercises.skip(1).toList(),
            ),
          ),
        );
      }
    } else {
      goToPage(completed * 2);
    }
  }

  // Validate inputs before completing a set.
  Future<void> completeSet(int index) async {
    if (saving || index != completed || restSeconds > 0) {
      return;
    }
    final weight = double.tryParse(weights[index].text);
    final repetitions = int.tryParse(reps[index].text);

    if (weight == null ||
        !weight.isFinite ||
        weight < 0 ||
        repetitions == null ||
        repetitions <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter valid weight and reps.')),
      );
      return;
    }

    setState(() => saving = true);

    try {
      await saveSet(index, weight, repetitions);
    } catch (_) {
      if (!mounted) return;

      setState(() => saving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save. Try again.')),
      );
      return;
    }

    if (!mounted) return;

    setState(() {
      completed++;
      saving = false;
    });
    if (completed < 3 || widget.remainingExercises.isNotEmpty) {
      startRest();
    } else {
      goToPage(5);
    }
  }

  // Release controllers when leaving the screen.
  @override
  void dispose() {
    pageController.dispose();
    restTimer?.cancel();
    for (final controller in [...weights, ...reps]) {
      controller.dispose();
    }
    super.dispose();
  }

  // Display previous workout in a separate dialog.
  void showHistory() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Previous workout'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (loadingHistory)
                const Text('Loading...')
              else if (historyError)
                const Text('Unable to load history')
              else if (previousSets.isEmpty)
                const Text('No previous workout yet')
              else ...[
                Text(previousSets.first['date'].toString().split('T').first),
                for (final record in previousSets)
                  ListTile(
                    title: Text("Set ${record['set']}"),
                    subtitle: Text(
                      "${record['weight']} kg - ${record['reps']} reps",
                    ),
                  ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // One compact set page.
  Widget setPage(int index) {
    final ready = index == completed && restSeconds == 0 && !saving;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('CURRENT SET'),
        const SizedBox(height: 12),
        Text(
          '${index + 1} / 3',
          style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: weights[index],
                enabled: index >= completed && !saving,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Weight (kg)',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: reps[index],
                enabled: index >= completed && !saving,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Reps',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: green),
            onPressed: ready ? () => completeSet(index) : null,
            child: Text(
              index < completed
                  ? 'Completed'
                  : saving
                  ? 'Saving...'
                  : 'Complete set',
            ),
          ),
        ),
      ],
    );
  }

  // Rest page between sets.
  Widget restPage(int afterSet) {
    final active = completed == afterSet && restSeconds > 0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F8F2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, color: green, size: 32),
          const SizedBox(height: 12),
          const Text('REST TIME'),
          Text(
            active
                ? '${restSeconds ~/ 60}:'
                      '${(restSeconds % 60).toString().padLeft(2, '0')}'
                : completed >= afterSet
                ? 'Done'
                : 'Upcoming',
            style: const TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.bold,
              color: green,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            afterSet == 3
                ? 'Next: ${widget.remainingExercises.first}'
                : 'Next: Set ${afterSet + 1}',
          ),
          const SizedBox(height: 16),
          if (active)
            LinearProgressIndicator(
              value: restSeconds / restDuration,
              color: green,
            ),
          TextButton(
            onPressed: active ? skipRest : null,
            child: const Text('Skip rest'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.name),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Previous workout',
            onPressed: showHistory,
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  LinearProgressIndicator(value: completed / 3, color: green),
                  const SizedBox(height: 8),
                  Text('$completed / 3 sets completed'),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Rest duration'),
                      DropdownButton<int>(
                        value: restDuration,
                        items: [60, 90, 120, 180].map((n) {
                          return DropdownMenuItem<int>(
                            value: n,
                            child: Text('$n seconds'),
                          );
                        }).toList(),
                        onChanged: restSeconds > 0 || saving
                            ? null
                            : (value) {
                                if (value != null) {
                                  setState(() => restDuration = value);
                                }
                              },
                      ),
                    ],
                  ),
                  Expanded(
                    child: PageView(
                      controller: pageController,
                      onPageChanged: (page) {
                        setState(() => currentPage = page);
                      },
                      children: [
                        for (final page in [
                          setPage(0),
                          restPage(1),
                          setPage(1),
                          restPage(2),
                          setPage(2),
                          if (widget.remainingExercises.isNotEmpty)
                            restPage(3)
                          else
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  completed == 3
                                      ? Icons.check_circle
                                      : Icons.lock_outline,
                                  size: 48,
                                  color: green,
                                ),
                                Text(
                                  completed == 3
                                      ? 'Exercise completed!'
                                      : 'Complete all three sets',
                                ),
                              ],
                            ),
                        ])
                          Center(child: SingleChildScrollView(child: page)),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int i = 0; i < 6; i++)
                        Container(
                          margin: const EdgeInsets.all(4),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: currentPage == i
                                ? green
                                : Colors.grey.shade300,
                          ),
                        ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: currentPage > 0
                            ? () => goToPage(currentPage - 1)
                            : null,
                        child: const Text('Previous'),
                      ),
                      TextButton(
                        onPressed: currentPage < 5
                            ? () => goToPage(currentPage + 1)
                            : null,
                        child: const Text('Next'),
                      ),
                    ],
                  ),
                  const Text(
                    'Swipe left or right',
                    style: TextStyle(color: Colors.grey),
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
