import 'exercise_screen.dart';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class ChestScreen extends StatelessWidget {
  const ChestScreen({super.key});

  // Store our three chest exercises.
  static const exercises = [
    'Pec Deck Fly',
    'Incline Chest Press',
    'High-to-Low Cable Fly',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Chest'), backgroundColor: Colors.white),

      // Automatically generate exercise cards.
      body: ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: exercises.length,
        itemBuilder: (context, index) {
          return Card(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFFDADADA)),
            ),
            child: ListTile(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ExerciseScreen(
                    name: exercises[index],
                    remainingExercises: exercises.skip(index + 1).toList(),
                  ),
                ),
              ),
              contentPadding: const EdgeInsets.all(16),
              leading: const Icon(Icons.fitness_center),
              title: Text(exercises[index]),
              subtitle: const Text('3 sets'),
              trailing: const Icon(Icons.chevron_right),
            ),
          );
        },
      ),
    );
  }
}
