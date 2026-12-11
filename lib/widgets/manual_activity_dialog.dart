// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../utils/manual_activity_store.dart';
import 'gym_settings_dialog.dart';

class ManualActivityDialog extends StatefulWidget {
  const ManualActivityDialog({
    super.key,
    required this.now,
    required this.initialDay,
    this.activity,
    this.coding = false,
  });

  final DateTime now;
  final int initialDay;
  final ManualActivity? activity;
  final bool coding;

  @override
  State<ManualActivityDialog> createState() => _ManualActivityDialogState();
}

class _ManualActivityDialogState extends State<ManualActivityDialog> {
  static const green = Color(0xFF306646);
  static const categories = [
    'Study',
    'Coding',
    'Futsal',
    'Guitar Practice',
    'Bible Study',
    'Prayer',
    'Rest',
    'Personal Work',
    'Custom Activity',
  ];

  late int day, start, end;
  late String category;
  late TextEditingController name;
  int revision = 0;

  @override
  void initState() {
    super.initState();
    day = widget.initialDay;
    start = widget.activity?.start ?? 900;
    end = widget.activity?.end ?? 960;
    category = widget.activity?.category ?? 'Study';
    if (!categories.contains(category)) {
      category = 'Custom Activity';
    }
    name = TextEditingController(text: widget.activity?.name ?? '');
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  bool get valid =>
      end > start &&
      (category != 'Custom Activity' || name.text.trim().isNotEmpty) &&
      (!widget.coding ||
          (start >= 300 &&
              end <= 1260 &&
              end - start >= 30 &&
              end - start <= 180));

  @override
  Widget build(BuildContext context) {
    final duration = end - start;
    return AlertDialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: Text(
        widget.activity == null ? 'Add activity' : 'Edit activity',
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      ),
      content: SizedBox(
        width: 340,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  for (int i = 0; i < 4; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: InkWell(
                          onTap: widget.activity != null
                              ? null
                              : () => setState(() => day = i),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: day == i ? green : const Color(0xFFF2F2F2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${const ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"][widget.now.add(Duration(days: i)).weekday - 1]} ${widget.now.add(Duration(days: i)).day}',
                              style: TextStyle(
                                fontSize: 11,
                                color: day == i ? Colors.white : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButton<String>(
                isExpanded: true,
                value: category,
                onChanged: widget.coding
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() => category = value);
                        }
                      },
                items: categories
                    .map(
                      (item) =>
                          DropdownMenuItem(value: item, child: Text(item)),
                    )
                    .toList(),
              ),
              if (category == 'Custom Activity')
                TextField(
                  controller: name,
                  maxLength: 60,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'Activity name',
                    counterText: '',
                  ),
                ),
              const SizedBox(height: 16),
              const Divider(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ActivityTimeWheel(
                      key: ValueKey('start-$revision'),
                      label: 'START TIME',
                      minutes: start,
                      onChanged: (v) => setState(() => start = v),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 168,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    color: const Color(0xFFE5E5E5),
                  ),
                  Expanded(
                    child: ActivityTimeWheel(
                      key: ValueKey('end-$revision'),
                      label: 'END TIME',
                      minutes: end,
                      onChanged: (v) => setState(() => end = v),
                    ),
                  ),
                ],
              ),
              const Divider(),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Duration',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                  Text(
                    duration > 0
                        ? '${duration ~/ 60}h ${duration % 60}m'
                        : '--',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: valid ? green : Colors.red,
                    ),
                  ),
                ],
              ),
              if (!valid)
                Text(
                  widget.coding
                      ? 'Choose 30–180 minutes between 5 AM and 9 PM.'
                      : 'Enter a name and a valid time range.',
                  style: const TextStyle(fontSize: 11, color: Colors.red),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => setState(() {
            start = widget.activity?.start ?? 900;
            end = widget.activity?.end ?? 960;
            revision++;
          }),
          child: const Text('Reset'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: green),
          onPressed: !valid
              ? null
              : () {
                  Navigator.pop(context, (
                    day,
                    ManualActivity(
                      id:
                          widget.activity?.id ??
                          DateTime.now().microsecondsSinceEpoch.toString(),
                      name: category == 'Custom Activity'
                          ? name.text.trim()
                          : category,
                      category: category,
                      start: start,
                      end: end,
                    ),
                  ));
                },
          child: Text(widget.activity == null ? 'Add' : 'Save'),
        ),
      ],
    );
  }
}
