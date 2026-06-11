import 'package:flutter/material.dart';
import 'database/database_helper.dart';
import 'screens/main_screen.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Init notification service + timezone
  await NotificationService.init();

  // Re-schedule reminder on every app start
  // (handles reinstalls, device restarts, etc.)
  final reminder = await DatabaseHelper.instance.getBedtimeReminderSettings();
  if (reminder['enabled'] == true) {
    await NotificationService.scheduleDailyReminder(
      hour:   reminder['hour']   as int,
      minute: reminder['minute'] as int,
    );
  }

  runApp(const SleepAnalyzerApp());
}

class SleepAnalyzerApp extends StatelessWidget {
  const SleepAnalyzerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sleep Analyzer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkPurpleTheme,
      home: const MainScreen(),
    );
  }
}