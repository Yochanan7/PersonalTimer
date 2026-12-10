// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class ActivityGap extends StatelessWidget {
  const ActivityGap({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 26),
      child: Row(
        children: [
          Container(width: 1, height: 44, color: const Color(0xFFDADADA)),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
