import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Sleep goal
  double _goalHours = 8.0;
  bool   _goalSaved = false;

  // Bedtime reminder
  bool      _reminderEnabled = false;
  TimeOfDay _reminderTime    = const TimeOfDay(hour: 22, minute: 0);
  bool      _reminderSaved   = false;

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final goal     = await DatabaseHelper.instance.getSleepGoalHours();
    final reminder = await DatabaseHelper.instance.getBedtimeReminderSettings();
    if (mounted) {
      setState(() {
        _goalHours       = goal;
        _reminderEnabled = reminder['enabled'] as bool;
        _reminderTime    = TimeOfDay(
          hour:   reminder['hour']   as int,
          minute: reminder['minute'] as int,
        );
        _loading = false;
      });
    }
  }

  // ── Goal ──────────────────────────────────────────────────────────────────
  Future<void> _saveGoal(double hours) async {
    await DatabaseHelper.instance.setSleepGoalHours(hours);
    setState(() { _goalHours = hours; _goalSaved = true; });
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _goalSaved = false);
  }

  // ── Reminder toggle ───────────────────────────────────────────────────────
  Future<void> _toggleReminder(bool value) async {
    if (value) {
      final granted = await NotificationService.requestPermissions();
      if (!granted && mounted) {
        _showPermissionDialog();
        return;
      }
    }
    setState(() => _reminderEnabled = value);
    await DatabaseHelper.instance.saveBedtimeReminder(
      enabled: value,
      hour:    _reminderTime.hour,
      minute:  _reminderTime.minute,
    );
    if (value) {
      await NotificationService.scheduleDailyReminder(
        hour:   _reminderTime.hour,
        minute: _reminderTime.minute,
      );
      _flashReminderSaved();
    } else {
      await NotificationService.cancelReminder();
    }
  }

  // ── Pick time ─────────────────────────────────────────────────────────────
  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary:   AppTheme.primaryPurple,
            onPrimary: Colors.white,
            surface:   AppTheme.cardDark,
            onSurface: AppTheme.textPrimary,
          ),
          timePickerTheme: TimePickerThemeData(
            backgroundColor: AppTheme.surfaceDark,
            hourMinuteShape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;
    await _applyReminderTime(picked);
  }

  Future<void> _applyReminderTime(TimeOfDay t) async {
    setState(() => _reminderTime = t);
    await DatabaseHelper.instance.saveBedtimeReminder(
      enabled: _reminderEnabled,
      hour:    t.hour,
      minute:  t.minute,
    );
    if (_reminderEnabled) {
      await NotificationService.scheduleDailyReminder(
          hour: t.hour, minute: t.minute);
    }
    _flashReminderSaved();
  }

  void _flashReminderSaved() {
    setState(() => _reminderSaved = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _reminderSaved = false);
    });
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Permission Required'),
        content: const Text(
          'Notification permission is needed to send bedtime reminders.\n\n'
          'Please allow notifications for Sleep Analyzer in your device Settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK',
                style: TextStyle(color: AppTheme.lightPurple)),
          ),
        ],
      ),
    );
  }

  // ── Formatting ────────────────────────────────────────────────────────────
  String _fmtTime(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    final p = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $p';
  }

  // ── Preset times ──────────────────────────────────────────────────────────
  static const _presets = [
    TimeOfDay(hour: 21, minute: 0),
    TimeOfDay(hour: 21, minute: 30),
    TimeOfDay(hour: 22, minute: 0),
    TimeOfDay(hour: 22, minute: 30),
    TimeOfDay(hour: 23, minute: 0),
    TimeOfDay(hour: 23, minute: 30),
  ];

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('⚙️  Settings'),
        backgroundColor: AppTheme.backgroundDark,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ──────────────────────────────────────────────────────────
                  // 🔔 BEDTIME REMINDER
                  // ──────────────────────────────────────────────────────────
                  _SectionHeader(
                    title: '🔔  Bedtime Reminder',
                    subtitle: 'Get notified every night when it\'s time to sleep',
                  ),
                  const SizedBox(height: 12),
                  _Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        // ── Toggle row ──────────────────────────────────────
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Daily Reminder',
                                    style: TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 15, fontWeight: FontWeight.w600,
                                    )),
                                const SizedBox(height: 2),
                                Text(
                                  _reminderEnabled
                                      ? 'Every day at ${_fmtTime(_reminderTime)}'
                                      : 'Turned off',
                                  style: TextStyle(
                                    color: _reminderEnabled
                                        ? AppTheme.lightPurple
                                        : AppTheme.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            Switch(
                              value: _reminderEnabled,
                              onChanged: _toggleReminder,
                              activeColor: AppTheme.primaryPurple,
                              activeTrackColor:
                                  AppTheme.primaryPurple.withOpacity(0.3),
                            ),
                          ],
                        ),

                        // ── Expanded content (only when ON) ─────────────────
                        AnimatedCrossFade(
                          duration: const Duration(milliseconds: 350),
                          crossFadeState: _reminderEnabled
                              ? CrossFadeState.showSecond
                              : CrossFadeState.showFirst,
                          firstChild: const SizedBox(width: double.infinity),
                          secondChild: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              // Divider
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                child: Divider(
                                  color: AppTheme.primaryPurple.withOpacity(0.3),
                                  height: 1,
                                ),
                              ),

                              // ── Time display (tap to change) ─────────────
                              GestureDetector(
                                onTap: _pickTime,
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppTheme.primaryPurple.withOpacity(0.2),
                                        AppTheme.deepPurple.withOpacity(0.35),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                        color:
                                            AppTheme.lightPurple.withOpacity(0.45)),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(9),
                                        decoration: BoxDecoration(
                                          color: AppTheme.primaryPurple
                                              .withOpacity(0.35),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: const Icon(Icons.alarm_rounded,
                                            color: AppTheme.lightPurple,
                                            size: 22),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text('Bedtime',
                                                style: TextStyle(
                                                  color: AppTheme.textSecondary,
                                                  fontSize: 11,
                                                )),
                                            Text(
                                              _fmtTime(_reminderTime),
                                              style: const TextStyle(
                                                color: AppTheme.textPrimary,
                                                fontSize: 28,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        children: [
                                          const Icon(Icons.edit_rounded,
                                              color: AppTheme.lightPurple,
                                              size: 16),
                                          const SizedBox(height: 2),
                                          Text('tap to\nchange',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                  color: AppTheme.lightPurple
                                                      .withOpacity(0.7),
                                                  fontSize: 9)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),

                              // ── Quick preset chips ────────────────────────
                              const Text('Quick Presets',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary, fontSize: 12)),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8, runSpacing: 8,
                                children: _presets.map((t) {
                                  final sel = _reminderTime.hour == t.hour &&
                                      _reminderTime.minute == t.minute;
                                  return GestureDetector(
                                    onTap: () => _applyReminderTime(t),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 180),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 7),
                                      decoration: BoxDecoration(
                                        color: sel
                                            ? AppTheme.primaryPurple
                                            : AppTheme.backgroundDark,
                                        borderRadius:
                                            BorderRadius.circular(20),
                                        border: Border.all(
                                          color: sel
                                              ? AppTheme.lightPurple
                                              : AppTheme.primaryPurple
                                                  .withOpacity(0.3),
                                        ),
                                      ),
                                      child: Text(
                                        _fmtTime(t),
                                        style: TextStyle(
                                          color: sel
                                              ? Colors.white
                                              : AppTheme.textSecondary,
                                          fontSize: 13,
                                          fontWeight: sel
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 14),

                              // ── Status banner ─────────────────────────────
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                child: _reminderSaved
                                    ? _StatusBanner(
                                        key: const ValueKey('saved'),
                                        icon: Icons.check_circle_rounded,
                                        color: Colors.green,
                                        text:
                                            'Saved! Reminder set for ${_fmtTime(_reminderTime)} every day ✓',
                                      )
                                    : _StatusBanner(
                                        key: const ValueKey('active'),
                                        icon: Icons.notifications_active_rounded,
                                        color: AppTheme.lightPurple,
                                        text:
                                            'You\'ll be notified every night at ${_fmtTime(_reminderTime)}',
                                      ),
                              ),
                              const SizedBox(height: 10),

                              // ── Test notification button ──────────────────
                              GestureDetector(
                                onTap: () async {
                                  await NotificationService
                                      .sendTestNotification();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      SnackBar(
                                        content: const Text(
                                            '🔔 Test notification fires in 5 seconds!'),
                                        backgroundColor:
                                            AppTheme.primaryPurple,
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10)),
                                      ),
                                    );
                                  }
                                },
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 10),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: AppTheme.lightPurple
                                            .withOpacity(0.4)),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.send_rounded,
                                          color: AppTheme.lightPurple,
                                          size: 15),
                                      SizedBox(width: 6),
                                      Text('Send Test Notification',
                                          style: TextStyle(
                                            color: AppTheme.lightPurple,
                                            fontSize: 13,
                                          )),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ──────────────────────────────────────────────────────────
                  // 🎯 SLEEP GOAL
                  // ──────────────────────────────────────────────────────────
                  _SectionHeader(
                    title: '🎯  Sleep Goal',
                    subtitle: 'How many hours do you want to sleep each night?',
                  ),
                  const SizedBox(height: 12),
                  _Card(
                    child: Column(children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${_goalHours.toStringAsFixed(1)} hours',
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 24, fontWeight: FontWeight.bold,
                            ),
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: _goalSaved
                                ? const Icon(Icons.check_circle_rounded,
                                    color: Colors.green,
                                    size: 28, key: ValueKey('s'))
                                : const Icon(Icons.nightlight_round,
                                    color: AppTheme.lightPurple,
                                    size: 28, key: ValueKey('i')),
                          ),
                        ],
                      ),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor:   AppTheme.primaryPurple,
                          inactiveTrackColor: AppTheme.primaryPurple.withOpacity(0.2),
                          thumbColor: AppTheme.lightPurple,
                          overlayColor: AppTheme.primaryPurple.withOpacity(0.2),
                          valueIndicatorColor: AppTheme.primaryPurple,
                          showValueIndicator: ShowValueIndicator.always,
                        ),
                        child: Slider(
                          value: _goalHours,
                          min: 4.0, max: 12.0, divisions: 16,
                          label: '${_goalHours.toStringAsFixed(1)}h',
                          onChanged:   (v) => setState(() => _goalHours = v),
                          onChangeEnd: _saveGoal,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text('4h', style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                          Text('Recommended: 7–9h', style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                          Text('12h', style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8, runSpacing: 6,
                        children: [6.0, 6.5, 7.0, 7.5, 8.0, 8.5, 9.0].map((h) {
                          final sel = (_goalHours - h).abs() < 0.1;
                          return GestureDetector(
                            onTap: () => _saveGoal(h),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: sel ? AppTheme.primaryPurple : AppTheme.backgroundDark,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: sel
                                      ? AppTheme.lightPurple
                                      : AppTheme.primaryPurple.withOpacity(0.3),
                                ),
                              ),
                              child: Text('${h.toStringAsFixed(1)}h',
                                  style: TextStyle(
                                    color: sel ? Colors.white : AppTheme.textSecondary,
                                    fontSize: 12,
                                    fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                                  )),
                            ),
                          );
                        }).toList(),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 24),

                  // ──────────────────────────────────────────────────────────
                  // 📊 RECOMMENDED BY AGE
                  // ──────────────────────────────────────────────────────────
                  const _SectionHeader(title: '📊  Recommended Sleep by Age'),
                  const SizedBox(height: 12),
                  const _Card(
                    child: Column(children: [
                      _AgeRow(age: 'Teen (14–17)',         hours: '8–10h'),
                      _AgeRow(age: 'Young Adult (18–25)',  hours: '7–9h'),
                      _AgeRow(age: 'Adult (26–64)',        hours: '7–9h'),
                      _AgeRow(age: 'Senior (65+)',         hours: '7–8h'),
                    ]),
                  ),
                  const SizedBox(height: 24),

                  // ──────────────────────────────────────────────────────────
                  // ℹ️ ABOUT
                  // ──────────────────────────────────────────────────────────
                  const _SectionHeader(title: 'ℹ️  About'),
                  const SizedBox(height: 12),
                  const _Card(
                    child: Column(children: [
                      _InfoRow(label: 'App',      value: 'Sleep Quality Analyzer'),
                      _InfoRow(label: 'Version',  value: '2.0.0'),
                      _InfoRow(label: 'Database', value: 'SQLite (local)'),
                      _InfoRow(label: 'Theme',    value: 'Deep Purple Dark'),
                    ]),
                  ),
                  const SizedBox(height: 60),
                ],
              ),
            ),
    );
  }
}

// ── Helper widgets ────────────────────────────────────────────────────────────

class _StatusBanner extends StatelessWidget {
  final IconData icon;
  final Color    color;
  final String   text;
  const _StatusBanner({super.key, required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: color.withOpacity(0.3)),
    ),
    child: Row(children: [
      Icon(icon, color: color, size: 15),
      const SizedBox(width: 8),
      Expanded(child: Text(text,
          style: TextStyle(color: color, fontSize: 12))),
    ]),
  );
}

class _SectionHeader extends StatelessWidget {
  final String title, subtitle;
  const _SectionHeader({super.key, required this.title, this.subtitle = ''});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(
          color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
      if (subtitle.isNotEmpty) ...[
        const SizedBox(height: 2),
        Text(subtitle, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      ],
    ],
  );
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppTheme.cardDark,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppTheme.primaryPurple.withOpacity(0.3)),
    ),
    child: child,
  );
}

class _AgeRow extends StatelessWidget {
  final String age, hours;
  const _AgeRow({super.key, required this.age, required this.hours});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(age, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13)),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: AppTheme.primaryPurple.withOpacity(0.2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(hours, style: const TextStyle(
            color: AppTheme.lightPurple, fontWeight: FontWeight.bold, fontSize: 12)),
      ),
    ]),
  );
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  const _InfoRow({super.key, required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
      Text(value,  style: const TextStyle(color: AppTheme.textPrimary,  fontSize: 13)),
    ]),
  );
}