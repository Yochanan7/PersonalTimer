import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../utils/day_countdown.dart';
import '../services/update_service.dart';
import '../widgets/category_card.dart';
import 'church_screen.dart';
import 'college_screen.dart';
import 'my_day_screen.dart';
import 'sports_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const green = Color(0xFF306646);

  late Timer _timer;
  DateTime _now = DayCountdown.nepalNow();
  bool _checkingUpdate = false;
  bool _installingUpdate = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DayCountdown.nepalNow());
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _checkForUpdate() async {
    if (_checkingUpdate || _installingUpdate) return;

    setState(() => _checkingUpdate = true);

    try {
      final update = await UpdateService.checkForUpdate();

      if (!mounted) return;

      if (update == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PersonalTimer is up to date.')),
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Version ${update.version} is available!'),
          duration: const Duration(seconds: 15),
          action: SnackBarAction(
            label: 'UPDATE',
            onPressed: () => unawaited(_installUpdate(update)),
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Update check failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _checkingUpdate = false);
    }
  }

  Future<void> _installUpdate(UpdateInfo update) async {
    if (_installingUpdate) return;

    setState(() => _installingUpdate = true);

    try {
      await UpdateService.downloadAndInstall(update);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Update failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _installingUpdate = false);
    }
  }

  void openPage(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final day = DayCountdown(_now);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Personal Timer',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              day.dateLabel,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Check for updates',
                        onPressed: _checkingUpdate || _installingUpdate
                            ? null
                            : _checkForUpdate,
                        icon: _checkingUpdate
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(
                                Icons.system_update,
                                color: green,
                                size: 28,
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Material(
                    color: const Color(0xFFF0F8F2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: const BorderSide(color: Color(0xFFDCEEE0)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => openPage(const MyDayScreen()),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.wb_sunny_outlined, color: green),
                                SizedBox(width: 10),
                                Text(
                                  'My Day',
                                  style: TextStyle(
                                    color: green,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Spacer(),
                                Icon(Icons.arrow_outward, color: green),
                              ],
                            ),
                            const SizedBox(height: 24),
                            Text(
                              day.sleeping
                                  ? 'NEXT DAY STARTS IN'
                                  : 'TIME LEFT TODAY',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 8),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                day.formatted,
                                style: const TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: green,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: day.progress,
                                minHeight: 8,
                                color: green,
                                backgroundColor: const Color(0xFFDCEEE0),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${(day.progress * 100).toStringAsFixed(1)}% passed',
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    '${((1 - day.progress) * 100).toStringAsFixed(1)}% left',
                                    textAlign: TextAlign.end,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'YOUR ACTIVITIES',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  CategoryCard(
                    label: 'College',
                    onPressed: () => openPage(const CollegeScreen()),
                  ),
                  const SizedBox(height: 12),
                  CategoryCard(
                    label: 'Sports',
                    onPressed: () => openPage(const SportsScreen()),
                  ),
                  const SizedBox(height: 12),
                  CategoryCard(
                    label: 'Church',
                    onPressed: () => openPage(const ChurchScreen()),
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
