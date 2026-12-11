import 'dart:async';

// Use the SDK Material widgets to keep runtime dependencies SDK-only.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/assessment.dart';
import '../models/assessment_countdown.dart';
import '../widgets/assessment_card.dart';
import '../widgets/weekly_contents.dart';

class ModuleScreen extends StatefulWidget {
  const ModuleScreen({
    required this.module,
    this.now = DateTime.now,
    super.key,
  });

  final CollegeModule module;
  final DateTime Function() now;

  @override
  State<ModuleScreen> createState() => _ModuleScreenState();
}

class _ModuleScreenState extends State<ModuleScreen> {
  late DateTime _today;
  late final AppLifecycleListener _lifecycle;
  Timer? _midnightTimer;

  @override
  void initState() {
    super.initState();
    final now = widget.now();
    _today = nepalDate(now);
    _scheduleRefresh(now);
    _lifecycle = AppLifecycleListener(onResume: _refresh);
  }

  void _refresh() {
    final now = widget.now();
    final today = nepalDate(now);
    if (today != _today) {
      setState(() => _today = today);
    }
    _scheduleRefresh(now);
  }

  void _scheduleRefresh(DateTime now) {
    _midnightTimer?.cancel();
    _midnightTimer = Timer(untilNextNepalDate(now), _refresh);
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final module = widget.module;
    final assessments = module.assessments.toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    final countdowns = [
      for (final assessment in assessments)
        AssessmentCountdown(assessment, _today),
    ];
    final upcoming = countdowns
        .where((countdown) => countdown.status == AssessmentStatus.upcoming)
        .length;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 688),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: [
                Text(
                  module.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text('${module.code} · ${module.credits} credits'),
                Text('Level 5 · ${module.term}'),
                const SizedBox(height: 20),
                WeeklyContents(
                  moduleCode: module.code,
                  totalWeeks: module.term == 'Full year' ? 29 : 14,
                ),
                const SizedBox(height: 12),

                const SizedBox(height: 12),
                Text(
                  '$upcoming upcoming assessment${upcoming == 1 ? '' : 's'}',
                ),
                for (final (index, assessment) in assessments.indexed)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: AssessmentCard(
                      assessment: assessment,
                      countdown: countdowns[index],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
