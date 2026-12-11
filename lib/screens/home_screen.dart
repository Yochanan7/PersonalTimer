import 'dart:async';

import '../widgets/account_button.dart';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../utils/day_countdown.dart';
import '../utils/daily_schedule.dart';
import '../widgets/day_overview_card.dart';
import '../services/update_service.dart';
import '../widgets/category_card.dart';
import 'church_screen.dart';
import 'college_screen.dart';
import 'my_day_screen.dart';
import 'gym_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const green = Color(0xFF306646);

  late Timer _timer;
  DateTime _now = DayCountdown.nepalNow();

  DailySettings _settings = const DailySettings();
  bool _loadingSettings = false;

  Future<void> refreshSettings() async {
    if (_loadingSettings) return;
    _loadingSettings = true;

    try {
      final settings = await DailySettings.load(_now);

      if (mounted) {
        setState(() => _settings = settings);
      }
    } catch (_) {
      // Keep the last valid settings.
    } finally {
      _loadingSettings = false;
    }
  }

  bool _checkingUpdate = false;
  bool _installingUpdate = false;

  @override
  void initState() {
    super.initState();
    refreshSettings();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DayCountdown.nepalNow());

        if (_settings.date != DailySettings.dateKey(_now)) {
          refreshSettings();
        }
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

  Future<void> openPage(Widget page) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));

    if (mounted) await refreshSettings();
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
                      const AccountButton(),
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

                  DayOverviewCard(
                    now: _now,
                    settings: _settings,
                    onTap: () => openPage(const MyDayScreen()),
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
                    label: 'Gym',
                    onPressed: () => openPage(const GymScreen()),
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
