import 'package:flutter/material.dart';
import '../models/sleep_entry.dart';
import '../theme/app_theme.dart';
import 'quality_stars.dart';

class SleepCard extends StatelessWidget {
  final SleepEntry    entry;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;     // ✏️ NEW

  const SleepCard({super.key, required this.entry, this.onDelete, this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.cardDark, AppTheme.primaryPurple.withOpacity(0.2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primaryPurple.withOpacity(0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(children: [
                  _MoodBubble(mood: entry.mood),
                  const SizedBox(width: 10),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_formatDate(entry.date),
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        )),
                    Text('${entry.bedTime}  →  ${entry.wakeTime}',
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  ]),
                ]),
                _ScoreBadge(score: entry.sleepScore),
              ],
            ),
            const SizedBox(height: 12),

            // Chips
            Wrap(spacing: 8, runSpacing: 6, children: [
              _InfoChip(icon: Icons.bedtime_outlined,
                  label: entry.durationFormatted, color: AppTheme.lightPurple),
              _InfoChip(icon: Icons.star_rounded,
                  label: entry.qualityLabel,      color: _qualityColor(entry.quality)),
              QualityStars(quality: entry.quality, size: 14),
            ]),

            if (entry.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(entry.notes,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontStyle: FontStyle.italic,
                    fontSize: 13,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
            ],

            // ✏️ Edit + Delete buttons row
            if (onEdit != null || onDelete != null) ...[
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (onEdit != null)
                    _ActionBtn(
                        icon: Icons.edit_outlined,
                        label: 'Edit',
                        color: AppTheme.lightPurple,
                        onTap: onEdit!),
                  if (onEdit != null && onDelete != null)
                    const SizedBox(width: 8),
                  if (onDelete != null)
                    _ActionBtn(
                        icon: Icons.delete_outline,
                        label: 'Delete',
                        color: Colors.redAccent,
                        onTap: onDelete!),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _formatDate(String date) {
    try {
      final p  = date.split('-');
      final dt = DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
      final now  = DateTime.now();
      final yest = now.subtract(const Duration(days: 1));
      if (dt.year == now.year  && dt.month == now.month  && dt.day == now.day)  return 'Today';
      if (dt.year == yest.year && dt.month == yest.month && dt.day == yest.day) return 'Yesterday';
      const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${m[dt.month - 1]} ${dt.day}, ${dt.year}';
    } catch (_) { return date; }
  }

  static Color _qualityColor(int q) {
    const map = {5: Colors.green, 4: Colors.lightGreen,
                 3: Colors.yellow, 2: Colors.orange, 1: Colors.red};
    return map[q] ?? Colors.grey;
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _MoodBubble extends StatelessWidget {
  final String mood;
  const _MoodBubble({required this.mood});
  static const _emojis = {
    'Happy':'😊','Neutral':'😐','Tired':'😴','Stressed':'😰','Groggy':'🥱'
  };
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: AppTheme.primaryPurple.withOpacity(0.2),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(_emojis[mood] ?? '😐', style: const TextStyle(fontSize: 22)),
  );
}

class _ScoreBadge extends StatelessWidget {
  final int score;
  const _ScoreBadge({required this.score});
  Color get _color {
    if (score >= 85) return Colors.green;
    if (score >= 70) return Colors.lightGreen;
    if (score >= 55) return Colors.yellow;
    if (score >= 40) return Colors.orange;
    return Colors.red;
  }
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: _color.withOpacity(0.15),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: _color.withOpacity(0.5)),
    ),
    child: Column(children: [
      Text('$score',
          style: TextStyle(color: _color, fontWeight: FontWeight.bold, fontSize: 18)),
      Text('score', style: TextStyle(color: _color.withOpacity(0.8), fontSize: 9)),
    ]),
  );
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String   label;
  final Color    color;
  const _InfoChip({required this.icon, required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withOpacity(0.4)),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: color, size: 13),
      const SizedBox(width: 4),
      Text(label,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    ]),
  );
}

class _ActionBtn extends StatelessWidget {
  final IconData     icon;
  final String       label;
  final Color        color;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.label,
      required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 4),
        Text(label,
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    ),
  );
}