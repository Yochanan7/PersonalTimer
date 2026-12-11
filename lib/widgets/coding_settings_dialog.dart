// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class CodingSettingsDialog extends StatefulWidget {
  const CodingSettingsDialog({
    super.key,
    required this.startMinutes,
    required this.durationMinutes,
  });

  final int startMinutes;
  final int durationMinutes;

  @override
  State<CodingSettingsDialog> createState() => _CodingSettingsDialogState();
}

class _CodingSettingsDialogState extends State<CodingSettingsDialog> {
  late int start;
  late int duration;

  @override
  void initState() {
    super.initState();
    start = widget.startMinutes;
    duration = widget.durationMinutes;
  }

  String formatTime(int minutes) {
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;

    return '${displayHour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')} $period';
  }

  void adjust(int minutes) {
    setState(() {
      start = (start + minutes).clamp(300, 1260 - duration).toInt();
    });
  }

  Future<void> pickTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: start ~/ 60, minute: start % 60),
    );

    if (selected != null && mounted) {
      setState(() {
        start = (selected.hour * 60 + selected.minute)
            .clamp(300, 1260 - duration)
            .toInt();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      title: const Text("Today's coding time"),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Start time'),
            TextButton.icon(
              onPressed: pickTime,
              icon: const Icon(Icons.access_time),
              label: Text(
                formatTime(start),
                style: const TextStyle(fontSize: 26),
              ),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final offset in [-10, -5, 5, 10])
                  OutlinedButton(
                    onPressed: () => adjust(offset),
                    child: Text('${offset > 0 ? '+' : ''}$offset min'),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(),
            Text('Coding duration: $duration min'),
            Slider(
              value: duration.toDouble(),
              min: 30,
              max: 180,
              divisions: 30,
              activeColor: const Color(0xFF306646),
              onChanged: (value) {
                setState(() {
                  duration = value.round();
                  start = start.clamp(300, 1260 - duration).toInt();
                });
              },
            ),
            const Divider(),
            const Text('Expected finish'),
            const SizedBox(height: 8),
            Text(
              formatTime(start + duration),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF306646),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            setState(() {
              start = 840;
              duration = 60;
            });
          },
          child: const Text('Reset'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF306646),
          ),
          onPressed: () {
            Navigator.pop(context, (start, duration));
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
