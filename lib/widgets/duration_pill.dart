// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class DurationPill extends StatelessWidget {
  const DurationPill({super.key, required this.minutes});

  final int minutes;

  static String label(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label(minutes),
        style: const TextStyle(fontSize: 11, color: Colors.black54),
      ),
    );
  }
}
