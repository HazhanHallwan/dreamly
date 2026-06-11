import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/sleep_entry.dart';
import '../theme/app_theme.dart';

class StatsTab extends StatefulWidget {
  const StatsTab({super.key});

  @override
  State<StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends State<StatsTab> {
  Map<String, dynamic> _stats       = {};
  List<SleepEntry>     _weekEntries = [];
  List<SleepEntry>     _allEntries  = [];
  bool                 _loading     = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final stats   = await DatabaseHelper.instance.getStats();
    final week    = await DatabaseHelper.instance.getEntriesForLastDays(7);
    final all     = await DatabaseHelper.instance.getAllEntries();
    if (mounted) {
      setState(() {
        _stats       = stats;
        _weekEntries = week;
        _allEntries  = all;
        _loading     = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sleep Statistics'), backgroundColor: AppTheme.backgroundDark),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (_stats['totalNights'] as int? ?? 0) == 0
              ? _emptyState()
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildOverview(),
                      const SizedBox(height: 20),
                      if (_weekEntries.isNotEmpty) ...[
                        _buildBarChart(),
                        const SizedBox(height: 20),
                      ],
                      _buildQualityDistribution(),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
    );
  }

  // ── Overview cards ───────────────────────────────────────────────────────
  Widget _buildOverview() {
    final total    = _stats['totalNights']  as int;
    final avgDur   = _stats['avgDuration']  as double;
    final avgQual  = _stats['avgQuality']   as double;
    final best     = _stats['bestNight']    as SleepEntry?;
    final avgHours = avgDur / 60;
    final avgMins  = avgDur.toInt() % 60;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Overview',
            style: TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Row(children: [
          _BigStat(title: 'Avg Duration',  value: '${avgHours.toStringAsFixed(0)}h ${avgMins}m',   sub: 'per night',       icon: Icons.access_time_rounded,  color: AppTheme.lightPurple),
          const SizedBox(width: 10),
          _BigStat(title: 'Avg Quality',   value: avgQual.toStringAsFixed(1),                      sub: '/ 5.0 stars',      icon: Icons.star_rounded,         color: const Color(0xFFFFD700)),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          _BigStat(title: 'Total Nights',  value: '$total',                                         sub: 'tracked',         icon: Icons.nights_stay_rounded,  color: Colors.tealAccent),
          const SizedBox(width: 10),
          if (best != null)
            _BigStat(title: 'Best Night',  value: best.durationFormatted,                           sub: '★ ${best.quality}/5', icon: Icons.emoji_events_rounded, color: Colors.amber),
        ]),
      ],
    );
  }

  // ── Bar chart ─────────────────────────────────────────────────────────────
  Widget _buildBarChart() {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Last 7 Days — Duration',
              style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 15)),
          const SizedBox(height: 4),
          const Text('Hours per night', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 12,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 3,
                  getDrawingHorizontalLine: (v) =>
                      FlLine(color: AppTheme.primaryPurple.withOpacity(0.2), strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (v, _) => Text('${v.toInt()}h',
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10)),
                    ),
                  ),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles:   const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, _) {
                        final i = v.toInt();
                        if (i < 0 || i >= _weekEntries.length) return const SizedBox();
                        final parts = _weekEntries[i].date.split('-');
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('${parts[2]}/${parts[1]}',
                              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 9)),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: _weekEntries.asMap().entries.map((e) {
                  final hours = e.value.durationMinutes / 60.0;
                  return BarChartGroupData(
                    x: e.key,
                    barRods: [
                      BarChartRodData(
                        toY: hours,
                        gradient: const LinearGradient(
                          colors: [AppTheme.primaryPurple, AppTheme.lightPurple],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                        width: 18,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Quality distribution ──────────────────────────────────────────────────
  Widget _buildQualityDistribution() {
    if (_allEntries.isEmpty) return const SizedBox();
    final counts = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    for (final e in _allEntries) counts[e.quality] = (counts[e.quality] ?? 0) + 1;
    final total = _allEntries.length;

    const labelColor = {
      5: (label: 'Excellent', color: Colors.green),
      4: (label: 'Good',      color: Colors.lightGreen),
      3: (label: 'Fair',      color: Colors.yellow),
      2: (label: 'Poor',      color: Colors.orange),
      1: (label: 'Terrible',  color: Colors.red),
    };

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Quality Distribution',
              style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 15)),
          const SizedBox(height: 14),
          for (int q = 5; q >= 1; q--) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                SizedBox(
                  width: 90,
                  child: Text('★$q ${labelColor[q]!.label}',
                      style: TextStyle(color: labelColor[q]!.color, fontSize: 12)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Stack(children: [
                    Container(
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppTheme.backgroundDark,
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: total > 0 ? (counts[q] ?? 0) / total : 0,
                      child: Container(
                        height: 18,
                        decoration: BoxDecoration(
                          color: labelColor[q]!.color.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 20,
                  child: Text('${counts[q] ?? 0}',
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                ),
              ]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _emptyState() => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: const [
      Icon(Icons.bar_chart_rounded, size: 64, color: AppTheme.textSecondary),
      SizedBox(height: 16),
      Text('No data yet', style: TextStyle(color: AppTheme.textPrimary, fontSize: 20, fontWeight: FontWeight.w600)),
      SizedBox(height: 8),
      Text('Log sleep entries to see your statistics',
          textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textSecondary)),
    ]),
  );
}

// ── Shared sub-widgets ───────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppTheme.cardDark,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppTheme.primaryPurple.withOpacity(0.3)),
    ),
    child: child,
  );
}

class _BigStat extends StatelessWidget {
  final String title, value, sub;
  final IconData icon;
  final Color    color;
  const _BigStat({required this.title, required this.value, required this.sub,
      required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: [AppTheme.cardDark, color.withOpacity(0.1)],
              begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
              Text(value,
                  style: const TextStyle(color: AppTheme.textPrimary, fontSize: 19, fontWeight: FontWeight.bold)),
              Text(sub, style: TextStyle(color: color, fontSize: 11)),
            ]),
          ),
        ]),
      ),
    );
  }
}