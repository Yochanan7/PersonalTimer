// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../utils/gym_schedule.dart';

class GymSettingsDialog extends StatefulWidget {
  const GymSettingsDialog({
    super.key,
    required this.startMinutes,
    required this.durationMinutes,
    this.now,
    this.initialDay = 0,
  });

  final int startMinutes;
  final int durationMinutes;
  final DateTime? now;
  final int initialDay;

  @override
  State<GymSettingsDialog> createState() => _GymSettingsDialogState();
}

class _GymSettingsDialogState extends State<GymSettingsDialog> {
  static const green = Color(0xFF306646);
  static const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  late DateTime base;
  late int selected;
  late int start;
  late int end;

  bool loading = false;
  bool saving = false;
  bool loadFailed = false;
  int request = 0;
  int revision = 0;

  int get duration => end - start;

  bool get valid =>
      start >= 300 && end <= 1260 && duration >= 30 && duration <= 180;

  DateTime dateAt(int index) => base.add(Duration(days: index));

  @override
  void initState() {
    super.initState();

    final now =
        widget.now ??
        DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 45));

    base = DateTime.utc(now.year, now.month, now.day);
    selected = widget.initialDay.clamp(0, 3).toInt();

    start = widget.startMinutes;
    end = start + widget.durationMinutes;

    selectDate(selected);
  }

  Future<void> selectDate(int index) async {
    final token = ++request;

    setState(() {
      selected = index;
      loading = true;
      loadFailed = false;
    });

    try {
      final saved = await GymSchedule.load(dateAt(index));

      if (!mounted || token != request) return;

      setState(() {
        start = saved?.$1 ?? 900;
        end = start + (saved?.$2 ?? 90);
        revision++;
        loading = false;
      });
    } catch (_) {
      if (!mounted || token != request) return;

      setState(() {
        loading = false;
        loadFailed = true;
      });
    }
  }

  Future<void> save() async {
    if (!valid || loading || saving || loadFailed) return;

    setState(() => saving = true);

    try {
      await GymSchedule.save(dateAt(selected), start, duration);

      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;

      setState(() => saving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save gym timing.')),
      );
    }
  }

  Widget dateChip(int index) {
    final date = dateAt(index);
    final active = selected == index;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Semantics(
          button: true,
          selected: active,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: saving ? null : () => selectDate(index),
            child: Container(
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? green : const Color(0xFFF2F2F2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${weekdays[date.weekday - 1]} ${date.day}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final disabled = loading || saving || loadFailed;

    return AlertDialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      contentPadding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      actionsPadding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      title: const Text(
        'Gym time',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      ),
      content: SizedBox(
        width: 340,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [for (int i = 0; i < 4; i++) dateChip(i)]),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 14),

              if (loading)
                const SizedBox(
                  height: 168,
                  child: Center(child: CircularProgressIndicator(color: green)),
                )
              else if (loadFailed)
                TextButton(
                  onPressed: () => selectDate(selected),
                  child: const Text('Could not load. Retry'),
                )
              else
                IgnorePointer(
                  ignoring: disabled,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ActivityTimeWheel(
                          key: ValueKey('start-$revision'),
                          label: 'START TIME',
                          minutes: start,
                          onChanged: (value) {
                            setState(() => start = value);
                          },
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 168,
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        color: const Color(0xFFE5E5E5),
                      ),
                      Expanded(
                        child: ActivityTimeWheel(
                          key: ValueKey('end-$revision'),
                          label: 'END TIME',
                          minutes: end,
                          onChanged: (value) {
                            setState(() => end = value);
                          },
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),

              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Workout duration',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ),
                  Text(
                    duration > 0
                        ? '${duration ~/ 60}h '
                              '${(duration % 60).toString().padLeft(2, '0')}m'
                        : '--',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: valid ? green : Colors.red,
                    ),
                  ),
                ],
              ),

              if (!valid && !disabled)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Choose 30–180 minutes between 5 AM and 9 PM.',
                    style: TextStyle(fontSize: 11, color: Colors.red),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: disabled
              ? null
              : () {
                  setState(() {
                    start = 900;
                    end = 990;
                    revision++;
                  });
                },
          child: const Text('Reset'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: green),
          onPressed: disabled || !valid ? null : save,
          child: Text(saving ? 'Saving...' : 'Save'),
        ),
      ],
    );
  }
}

class ActivityTimeWheel extends StatefulWidget {
  const ActivityTimeWheel({
    super.key,
    required this.label,
    required this.minutes,
    required this.onChanged,
  });

  final String label;
  final int minutes;
  final ValueChanged<int> onChanged;

  @override
  State<ActivityTimeWheel> createState() => ActivityTimeWheelState();
}

class ActivityTimeWheelState extends State<ActivityTimeWheel> {
  static const green = Color(0xFF306646);

  late int hour;
  late int minute;
  late bool pm;

  late FixedExtentScrollController hourController;
  late FixedExtentScrollController minuteController;

  @override
  void initState() {
    super.initState();

    final h = widget.minutes ~/ 60;

    hour = h % 12 == 0 ? 12 : h % 12;
    minute = widget.minutes % 60;
    pm = h >= 12;

    hourController = FixedExtentScrollController(initialItem: 1200 + hour - 1);

    minuteController = FixedExtentScrollController(initialItem: 6000 + minute);
  }

  @override
  void dispose() {
    hourController.dispose();
    minuteController.dispose();
    super.dispose();
  }

  void emit() {
    widget.onChanged((hour % 12 + (pm ? 12 : 0)) * 60 + minute);
  }

  Widget wheel({
    required int count,
    required int selected,
    required bool isHour,
    required FixedExtentScrollController controller,
    required ValueChanged<int> onChanged,
  }) {
    return Expanded(
      child: SizedBox(
        height: 114,
        child: ListWheelScrollView.useDelegate(
          controller: controller,
          itemExtent: 38,
          diameterRatio: 2.2,
          perspective: 0.002,
          physics: const FixedExtentScrollPhysics(),
          onSelectedItemChanged: (index) {
            onChanged(index % count);
          },
          childDelegate: ListWheelChildBuilderDelegate(
            childCount: count * 200,
            builder: (context, index) {
              final value = index % count;
              final active = value == selected;
              final number = isHour ? value + 1 : value;

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? Colors.black : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    number.toString().padLeft(2, '0'),
                    style: TextStyle(
                      fontSize: active ? 28 : 20,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                      color: active ? Colors.white : const Color(0xFFB8B8B8),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget periodButton(String label, bool value) {
    final active = pm == value;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => pm = value);
          emit();
        },
        child: Container(
          height: 30,
          alignment: Alignment.center,
          color: active ? green : Colors.white,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: active ? Colors.white : Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            wheel(
              count: 12,
              selected: hour - 1,
              isHour: true,
              controller: hourController,
              onChanged: (value) {
                setState(() => hour = value + 1);
                emit();
              },
            ),
            const Text(
              ':',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            wheel(
              count: 60,
              selected: minute,
              isHour: false,
              controller: minuteController,
              onChanged: (value) {
                setState(() => minute = value);
                emit();
              },
            ),
          ],
        ),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFCCCCCC)),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Row(
            children: [periodButton('AM', false), periodButton('PM', true)],
          ),
        ),
      ],
    );
  }
}
