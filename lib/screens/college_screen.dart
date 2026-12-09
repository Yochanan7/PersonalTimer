import 'dart:async';

// Use the SDK Material widgets to keep runtime dependencies SDK-only.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/college_modules.dart';
import '../data/weekly_timetable.dart';
import '../models/class_countdown.dart';
import '../widgets/class_countdown_card.dart';
import 'module_screen.dart';
import '../models/nepal_time.dart';
import '../utils/class_date_formatter.dart';

class CollegeScreen extends StatefulWidget {
  const CollegeScreen({this.now = DateTime.now, super.key});

  final DateTime Function() now;

  @override
  State<CollegeScreen> createState() => _CollegeScreenState();
}

class _CollegeScreenState extends State<CollegeScreen> {
  late final AppLifecycleListener _lifecycle;
  late DateTime _now;
  Timer? _timer;
  bool _isCurrent = false;
  bool _isResumed = false;

  @override
  void initState() {
    super.initState();
    _now = widget.now();
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    _isResumed =
        lifecycleState == null || lifecycleState == AppLifecycleState.resumed;
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycleChange);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isCurrent = ModalRoute.isCurrentOf(context) ?? true;
    _now = widget.now();
    _scheduleTick();
  }

  void _onLifecycleChange(AppLifecycleState state) {
    _isResumed = state == AppLifecycleState.resumed;
    if (_isResumed) {
      _tick();
    } else {
      _timer?.cancel();
    }
  }

  void _tick() {
    if (!_isCurrent || !_isResumed) return;
    setState(() => _now = widget.now());
    _scheduleTick();
  }

  void _scheduleTick() {
    _timer?.cancel();
    if (!_isCurrent || !_isResumed) return;

    const second = Duration.microsecondsPerSecond;
    final elapsed = _now.microsecondsSinceEpoch % second;
    _timer = Timer(Duration(microseconds: second - elapsed), _tick);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cards =
        [
          for (final (index, module) in collegeModules.indexed)
            (
              index: index,
              code: module.code,
              label: module.label,
              countdown: classCountdown(weeklyTimetable[module.code]!, _now),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ModuleScreen(module: module),
                ),
              ),
            ),
          (
            index: collegeModules.length,
            code: 'SYP',
            label: 'SYP',
            countdown: classCountdown(weeklyTimetable['SYP']!, _now),
            onTap: null,
          ),
        ]..sort((a, b) {
          final durationOrder = a.countdown.secondsRemaining.compareTo(
            b.countdown.secondsRemaining,
          );

          return durationOrder == 0
              ? a.index.compareTo(b.index)
              : durationOrder;
        });

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        toolbarHeight: 76,
        title: Column(
          children: [
            const Text('College'),
            const SizedBox(height: 4),
            Text(
              ClassDateFormatter.fullDate(nepalDate(_now)),
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF737373),
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 488),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (position, card) in cards.indexed)
                    Padding(
                      key: ValueKey(card.code),
                      padding: EdgeInsets.only(top: position == 0 ? 0 : 8),
                      child: ClassCountdownCard(
                        moduleName: card.label,
                        countdown: card.countdown,
                        now: _now,
                        onTap: card.onTap,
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
