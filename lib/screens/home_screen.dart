// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../widgets/category_card.dart';
import 'church_screen.dart';
import 'college_screen.dart';
import 'sports_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CategoryCard(
                    label: 'College',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const CollegeScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  CategoryCard(
                    label: 'Sports',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SportsScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  CategoryCard(
                    label: 'Church',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ChurchScreen(),
                      ),
                    ),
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
