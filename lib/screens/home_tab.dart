import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/sleep_entry.dart';
import '../theme/app_theme.dart';
import '../widgets/sleep_card.dart';
import 'settings_screen.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  SleepEntry?           _latest;
  Map<String, dynamic>  _stats    = {};
  int                   _streak   = 0;
  double                _goalHours = 8.0;
  bool                  _loading  = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final results = await Future.wait([
      DatabaseHelper.instance.getLatestEntry(),
      DatabaseHelper.instance.getStats(),
      DatabaseHelper.instance.getSleepStreak(),
      DatabaseHelper.instance.getSleepGoalHours(),
    ]);
    if (mounted) {
      setState(() {
        _latest    = results[0] as SleepEntry?;
        _stats     = results[1] as Map<String, dynamic>;
        _streak    = results[2] as int;
        _goalHours = results[3] as double;
        _loading   = false;
      });
    }
  }

  Future<void> _openSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
    _load(); // refresh after settings change
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 5)  return 'Good Night 🌙';
    if (h < 12) return 'Good Morning ☀️';
    if (h < 17) return 'Good Afternoon 🌤️';
    if (h < 21) return 'Good Evening 🌆';
    return 'Good Night 🌙';
  }

  // 💡 Smart tip based on data
  ({String emoji, String title, String body}) get _tip {
    final total  = _stats['totalNights'] as int? ?? 0;
    final avgDur = _stats['avgDuration'] as double? ?? 0.0;
    final avgQ   = _stats['avgQuality']  as double? ?? 0.0;
    final avgH   = avgDur / 60.0;

    if (total == 0)   return (emoji:'🌙', title:'Start Tracking',
        body:'Log your first sleep entry to unlock personalized insights!');
    if (_streak >= 7) return (emoji:'🔥', title:'On Fire!',
        body:'${_streak}-day logging streak! Consistency trains your sleep clock.');
    if (avgH < 6.0)   return (emoji:'⏰', title:'Sleep More',
        body:'You average ${avgH.toStringAsFixed(1)}h. Adults need 7–9 hours for peak performance.');
    if (avgH > 9.5)   return (emoji:'☀️', title:'Rise Earlier',
        body:'Sleeping over 9.5h can cause grogginess — try a fixed wake-up time.');
    if (avgQ < 2.5)   return (emoji:'📵', title:'Improve Quality',
        body:'Limit screens 1 hour before bed and keep your room cool (65–68°F / 18–20°C).');
    if (avgQ >= 4.5)  return (emoji:'⭐', title:'Sleep Champion',
        body:'Excellent quality! Your consistent routine is paying off. Keep it up.');
    return (emoji:'💜', title:'Good Progress',
        body:'You\'re building healthy sleep habits. Aim for the same bedtime every night.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Header ──────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.deepPurple, AppTheme.backgroundDark],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left: greeting + streak
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_greeting,
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 22, fontWeight: FontWeight.bold,
                                )),
                            const SizedBox(height: 4),
                            const Text('Track your sleep quality',
                                style: TextStyle(
                                  color: AppTheme.textSecondary, fontSize: 13)),
                            if (_streak > 0) ...[
                              const SizedBox(height: 8),
                              _StreakBadge(streak: _streak),
                            ],
                          ],
                        ),
                      ),
                      // Right: settings + icon
                      Column(
                        children: [
                          GestureDetector(
                            onTap: _openSettings,
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: AppTheme.cardDark,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: AppTheme.primaryPurple.withOpacity(0.4)),
                              ),
                              child: const Icon(Icons.settings_outlined,
                                  color: AppTheme.textSecondary, size: 20),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: 46, height: 46,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [AppTheme.primaryPurple, AppTheme.lightPurple],
                              ),
                            ),
                            child: const Icon(Icons.nightlight_round,
                                color: Colors.white, size: 24),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Body ─────────────────────────────────────────────────────────
          if (_loading)
            const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()))
          else
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Quick stat cards
                  _buildStatCards(),
                  const SizedBox(height: 16),

                  // 🎯 Goal progress
                  _buildGoalCard(),
                  const SizedBox(height: 16),

                  // 💡 Sleep tip
                  _buildTipCard(),
                  const SizedBox(height: 20),

                  // Last night
                  const Text('Last Night',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 18, fontWeight: FontWeight.w600,
                      )),
                  const SizedBox(height: 8),
                  _latest != null
                      ? SleepCard(entry: _latest!)
                      : _emptyState(),

                  const SizedBox(height: 100),
                ]),
              ),
            ),
        ],
      ),
    );
  }

  // ── Sub-builders ──────────────────────────────────────────────────────────

  Widget _buildStatCards() {
    final total   = _stats['totalNights'] as int? ?? 0;
    final avgDur  = _stats['avgDuration'] as double? ?? 0.0;
    final avgQual = _stats['avgQuality']  as double? ?? 0.0;
    return Row(children: [
      _SmallStat(title:'Nights',     value:'$total',
          icon:Icons.nights_stay_rounded,  color:AppTheme.lightPurple),
      const SizedBox(width:10),
      _SmallStat(title:'Avg Sleep',
          value: total > 0 ? '${(avgDur/60).toStringAsFixed(1)}h' : '--',
          icon:Icons.access_time_rounded, color:Colors.tealAccent),
      const SizedBox(width:10),
      _SmallStat(title:'Avg Quality',
          value: total > 0 ? avgQual.toStringAsFixed(1) : '--',
          icon:Icons.star_rounded, color:const Color(0xFFFFD700)),
    ]);
  }

  Widget _buildGoalCard() {
    final avgDur  = _stats['avgDuration'] as double? ?? 0.0;
    final avgH    = avgDur / 60.0;
    final total   = _stats['totalNights'] as int? ?? 0;
    final progress = total > 0 ? (avgH / _goalHours).clamp(0.0, 1.0) : 0.0;
    final pct      = (progress * 100).toInt();

    Color barColor;
    if (pct >= 90)      barColor = Colors.green;
    else if (pct >= 70) barColor = AppTheme.lightPurple;
    else if (pct >= 50) barColor = Colors.orange;
    else                barColor = Colors.red;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.primaryPurple.withOpacity(0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('🎯  Sleep Goal',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w600, fontSize: 15,
                )),
            Text('${_goalHours.toStringAsFixed(1)}h target',
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 12),
        Stack(children: [
          Container(
            height: 12,
            decoration: BoxDecoration(
              color: AppTheme.backgroundDark,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          LayoutBuilder(
            builder: (_, c) => AnimatedContainer(
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOut,
              width: c.maxWidth * progress,
              height: 12,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [barColor.withOpacity(0.7), barColor],
                ),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              total > 0
                  ? 'Averaging ${(avgDur / 60).toStringAsFixed(1)}h'
                  : 'No data yet',
              style: TextStyle(color: barColor, fontSize: 13, fontWeight: FontWeight.w600),
            ),
            Text('$pct%', style: TextStyle(color: barColor, fontSize: 13)),
          ],
        ),
      ]),
    );
  }

  Widget _buildTipCard() {
    final t = _tip;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryPurple.withOpacity(0.25),
            AppTheme.deepPurple.withOpacity(0.4),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.lightPurple.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.emoji, style: const TextStyle(fontSize: 30)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('💡  ${t.title}',
                  style: const TextStyle(
                    color: AppTheme.accentPurple,
                    fontWeight: FontWeight.bold, fontSize: 14,
                  )),
              const SizedBox(height: 4),
              Text(t.body,
                  style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13)),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.all(30),
    decoration: BoxDecoration(
      color: AppTheme.cardDark,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppTheme.primaryPurple.withOpacity(0.3)),
    ),
    child: const Column(children: [
      Icon(Icons.bedtime_off_rounded, size: 48, color: AppTheme.textSecondary),
      SizedBox(height: 12),
      Text('No sleep data yet',
          style: TextStyle(
            color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
      SizedBox(height: 6),
      Text('Tap the ＋ button to log your first sleep entry',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
    ]),
  );
}

// ── Shared small widgets ──────────────────────────────────────────────────────

class _StreakBadge extends StatelessWidget {
  final int streak;
  const _StreakBadge({required this.streak});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.orange.withOpacity(0.15),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.orange.withOpacity(0.5)),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      const Text('🔥', style: TextStyle(fontSize: 14)),
      const SizedBox(width: 4),
      Text('$streak-day streak',
          style: const TextStyle(
            color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold)),
    ]),
  );
}

class _SmallStat extends StatelessWidget {
  final String   title, value;
  final IconData icon;
  final Color    color;
  const _SmallStat({required this.title, required this.value,
      required this.icon, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.cardDark, color.withOpacity(0.1)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 6),
        Text(value,
            style: const TextStyle(
              color: AppTheme.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
        Text(title,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
      ]),
    ),
  );
}