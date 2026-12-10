import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({required this.name, super.key});

  final String name;

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  static const green = Color(0xFF306646);

  // Store weight and repetitions for each set.
  final weights = List.generate(3, (_) => TextEditingController());

  final reps = List.generate(3, (_) => TextEditingController());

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
    if (completed < 3) startRest();
  }

  // Release controllers when leaving the screen.
  @override
  void dispose() {
    restTimer?.cancel();
    for (final controller in [...weights, ...reps]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text(widget.name), backgroundColor: Colors.white),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F4F4),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('PREVIOUS WORKOUT'),
                const SizedBox(height: 12),
                if (loadingHistory)
                  const Text('Loading history...')
                else if (historyError)
                  const Text('Unable to load history')
                else if (previousSets.isEmpty)
                  const Text('No previous workout yet')
                else ...[
                  Text(previousSets.first['date'].toString().split('T').first),
                  const SizedBox(height: 12),
                  for (final record in previousSets)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Set ${record['set']}"),
                          Text("${record['weight']} kg"),
                          Text("${record['reps']} reps"),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('TODAY\'S WORKOUT', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Rest duration'),
              DropdownButton<int>(
                value: restDuration,
                items: [60, 90, 120, 180].map((seconds) {
                  return DropdownMenuItem<int>(
                    value: seconds,
                    child: Text('$seconds seconds'),
                  );
                }).toList(),
                onChanged: restSeconds > 0
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() => restDuration = value);
                        }
                      },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Generate three editable sets.
          for (int i = 0; i < 3; i++) ...[
            Row(
              children: [
                Text('Set ${i + 1}'),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: weights[i],
                    enabled: i >= completed && !saving,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'kg',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: reps[i],
                    enabled: i >= completed && !saving,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Reps',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                Checkbox(
                  activeColor: green,
                  value: i < completed,
                  onChanged: i == completed && restSeconds == 0 && !saving
                      ? (_) => completeSet(i)
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],

          if (restSeconds > 0) ...[
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F8F2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text('REST TIME'),
                  Text(
                    '${restSeconds ~/ 60}:'
                    '${(restSeconds % 60).toString().padLeft(2, '0')}',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: green,
                    ),
                  ),
                  LinearProgressIndicator(
                    value: restSeconds / restDuration,
                    color: green,
                  ),
                  TextButton(
                    onPressed: skipRest,
                    child: const Text('Skip rest'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Display workout progress.
          LinearProgressIndicator(
            value: completed / 3,
            color: green,
            backgroundColor: const Color(0xFFE5E5E5),
          ),
          const SizedBox(height: 12),
          Text('$completed of 3 sets completed'),

          if (completed == 3)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: Text(
                'Exercise completed!',
                style: TextStyle(
                  color: green,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
