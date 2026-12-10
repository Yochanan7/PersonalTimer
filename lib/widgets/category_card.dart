// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class CategoryCard extends StatelessWidget {
  const CategoryCard({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback onPressed;

  IconData get icon => switch (label) {
    'College' => Icons.school_outlined,
    'Sports' => Icons.emoji_events_outlined,
    'Church' => Icons.church_outlined,
    _ => Icons.calendar_today_outlined,
  };

  String get subtitle => switch (label) {
    'College' => 'Classes and assessments',
    'Sports' => 'Physical activities',
    'Church' => 'Fellowship and ministry',
    _ => '',
  };

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.black,
        backgroundColor: Colors.white,
        minimumSize: const Size(0, 80),
        padding: const EdgeInsets.all(16),
        side: const BorderSide(color: Color(0xFFDADADA)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFF4F4F4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 25),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }
}
