// Use the SDK Material widgets to keep runtime dependencies SDK-only.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class CategoryCard extends StatelessWidget {
  const CategoryCard({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.black,
        minimumSize: const Size(0, 96),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        side: const BorderSide(color: Color(0xFFDADADA)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
        animationDuration: Duration.zero,
        splashFactory: NoSplash.splashFactory,
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}
