import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/church_schedule.dart';
import '../data/special_events.dart';
import '../models/class_countdown.dart';
import '../models/nepal_time.dart';
import '../models/special_event_countdown.dart';
import '../utils/class_date_formatter.dart';
import '../widgets/church_countdown_card.dart';

class ChurchScreen extends StatefulWidget {
  const ChurchScreen({this.now = DateTime.now, super.key});

  final DateTime Function() now;

  @override
  State<ChurchScreen> createState() => _ChurchScreenState();
}

class _ChurchScreenState extends State<ChurchScreen> {
  late DateTime _now;
  late final AppLifecycleListener _lifecycle;

  Timer? _timer;
  bool _isCurrent = false;
  bool _isResumed = false;

  @override
  void initState() {
    super.initState();

    _now = widget.now();

    final state = WidgetsBinding.instance.lifecycleState;

    _isResumed = state == null || state == AppLifecycleState.resumed;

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
    if (!mounted || !_isCurrent || !_isResumed) {
      return;
    }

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

  String _time(Duration time) {
    final hours = time.inHours.toString().padLeft(2, '0');

    final minutes = (time.inMinutes % 60).toString().padLeft(2, '0');

    return '$hours:$minutes';
  }

  String _duration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;

    if (hours == 0) return '${minutes}m';
    if (minutes == 0) return '${hours}h';

    return '${hours}h ${minutes}m';
  }

  String _remaining(int seconds) {
    final hours = (seconds ~/ 3600).toString().padLeft(2, '0');

    final minutes = (seconds ~/ 60 % 60).toString().padLeft(2, '0');

    final secs = (seconds % 60).toString().padLeft(2, '0');

    return '$hours:$minutes:$secs remaining';
  }

  Widget _sectionHeader(String title, IconData icon, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF737373)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: Color(0xFF737373)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final weeklyCards = <ChurchCountdownCard>[];
    final specialCards = <ChurchCountdownCard>[];

    for (final entry in churchSchedule.entries) {
      final session = entry.value;

      final countdown = classCountdown([session], _now);

      weeklyCards.add(
        ChurchCountdownCard(
          key: ValueKey(entry.key),
          name: entry.key,
          date: countdown.occurrenceDate!,
          now: _now,
          seconds: countdown.secondsRemaining,
          isOngoing: countdown.isOngoing,
          timeLabel: '${_time(session.start)} – ${_time(session.end)}',
          durationLabel: countdown.isOngoing
              ? _remaining(countdown.secondsRemaining)
              : '${_duration(session.end - session.start)} duration',
        ),
      );
    }

    for (final event in specialEvents) {
      final countdown = specialEventCountdown(event, _now);

      specialCards.add(
        ChurchCountdownCard(
          key: ValueKey(event.name),
          name: event.name,
          date: event.date,
          now: _now,
          seconds: countdown.secondsRemaining,
          isOngoing: false,
          isSpecial: true,
          isCompleted: countdown.isCompleted,
          timeLabel: _time(Duration(hours: event.hour, minutes: event.minute)),
          durationLabel: 'One-time event',
        ),
      );
    }

    weeklyCards.sort((a, b) {
      if (a.isOngoing != b.isOngoing) {
        return a.isOngoing ? -1 : 1;
      }

      final order = a.seconds.compareTo(b.seconds);

      return order == 0 ? a.name.compareTo(b.name) : order;
    });

    specialCards.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }

      final order = a.seconds.compareTo(b.seconds);

      return order == 0 ? a.date.compareTo(b.date) : order;
    });

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        toolbarHeight: 76,
        title: Column(
          children: [
            const Text('Church'),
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
                  _sectionHeader(
                    'Weekly Activities',
                    Icons.repeat,
                    'Repeats weekly',
                  ),

                  for (final card in weeklyCards)
                    Padding(
                      key: ValueKey('weekly-${card.name}'),
                      padding: const EdgeInsets.only(bottom: 8),
                      child: card,
                    ),

                  const SizedBox(height: 16),
                  const Divider(),

                  _sectionHeader(
                    'Special Events',
                    Icons.event_outlined,
                    'One-time events',
                  ),

                  for (final card in specialCards)
                    Padding(
                      key: ValueKey('special-${card.name}'),
                      padding: const EdgeInsets.only(bottom: 8),
                      child: card,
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
