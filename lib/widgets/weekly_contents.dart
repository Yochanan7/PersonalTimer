// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/weekly_topics.dart';

class WeeklyContents extends StatelessWidget {
  const WeeklyContents({
    super.key,
    required this.moduleCode,
    required this.totalWeeks,
  });

  final String moduleCode;
  final int totalWeeks;

  @override
  Widget build(BuildContext context) {
    final topics = weeklyTopics[moduleCode] ?? {};
    final weeks = topics.keys.where((week) => topics[week]!.isNotEmpty).toList()
      ..sort();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        leading: const Icon(Icons.menu_book_outlined),
        title: const Text(
          'Table of Contents',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('${weeks.length} available weeks'),
        children: [
          if (weeks.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text('Topics not added yet'),
            ),
          for (final week in weeks) ...[
            const Divider(height: 1, color: Color(0xFFE5E5E5)),
            ExpansionTile(
              key: PageStorageKey('$moduleCode-week-$week'),
              shape: const Border(),
              collapsedShape: const Border(),
              leading: const Icon(Icons.folder_outlined, size: 22),
              title: Text(
                'Week $week',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('${topics[week]!.length} categories'),
              children: [
                Container(
                  margin: const EdgeInsets.fromLTRB(24, 0, 12, 12),
                  padding: const EdgeInsets.only(left: 10),
                  decoration: const BoxDecoration(
                    border: Border(
                      left: BorderSide(color: Color(0xFFD0D0D0), width: 2),
                    ),
                  ),
                  child: Column(
                    children: [
                      for (final category in topics[week]!.entries)
                        Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ExpansionTile(
                            key: PageStorageKey(
                              '$moduleCode-$week-${category.key}',
                            ),
                            shape: const Border(),
                            collapsedShape: const Border(),
                            tilePadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                            ),
                            leading: const Icon(
                              Icons.folder_open_outlined,
                              size: 18,
                            ),
                            title: Text(
                              category.key,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${category.value.length} topics',
                              style: const TextStyle(fontSize: 12),
                            ),
                            children: [
                              for (final (index, topic)
                                  in category.value.indexed)
                                ListTile(
                                  dense: true,
                                  contentPadding: const EdgeInsets.only(
                                    left: 24,
                                    right: 12,
                                  ),
                                  leading: Text(
                                    '${index + 1}.',
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                  title: Text(
                                    topic,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
