class SleepEntry {
  final int?     id;
  final String   date;
  final String   bedTime;
  final String   wakeTime;
  final int      durationMinutes;
  final int      quality;   // 1–5
  final String   mood;
  final String   notes;
  final DateTime createdAt;

  SleepEntry({
    this.id,
    required this.date,
    required this.bedTime,
    required this.wakeTime,
    required this.durationMinutes,
    required this.quality,
    required this.mood,
    this.notes = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // ── Serialisation ────────────────────────────────────────────────────────
  Map<String, dynamic> toMap() => {
        'id':              id,
        'date':            date,
        'bedTime':         bedTime,
        'wakeTime':        wakeTime,
        'durationMinutes': durationMinutes,
        'quality':         quality,
        'mood':            mood,
        'notes':           notes,
        'createdAt':       createdAt.toIso8601String(),
      };

  factory SleepEntry.fromMap(Map<String, dynamic> m) => SleepEntry(
        id:              m['id'],
        date:            m['date'],
        bedTime:         m['bedTime'],
        wakeTime:        m['wakeTime'],
        durationMinutes: m['durationMinutes'],
        quality:         m['quality'],
        mood:            m['mood'],
        notes:           m['notes'] ?? '',
        createdAt:       DateTime.parse(m['createdAt']),
      );

  // ── Computed helpers ─────────────────────────────────────────────────────
  String get durationFormatted {
    final h = durationMinutes ~/ 60;
    final m = durationMinutes % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }

  String get qualityLabel {
    const labels = {1: 'Terrible', 2: 'Poor', 3: 'Fair', 4: 'Good', 5: 'Excellent'};
    return labels[quality] ?? 'Unknown';
  }

  /// 0–100 score combining duration (max 8 h) and quality rating.
  int get sleepScore {
    final durScore     = (durationMinutes / 480.0).clamp(0.0, 1.0) * 50;
    final qualityScore = (quality / 5.0) * 50;
    return (durScore + qualityScore).round();
  }

  String get sleepScoreLabel {
    final s = sleepScore;
    if (s >= 85) return 'Excellent';
    if (s >= 70) return 'Good';
    if (s >= 55) return 'Fair';
    if (s >= 40) return 'Poor';
    return 'Terrible';
  }

  /// Returns duration in minutes. Handles crossing midnight.
  static int calculateDuration(String bedTime, String wakeTime) {
    final b = bedTime.split(':');
    final w = wakeTime.split(':');
    int bedMin  = int.parse(b[0]) * 60 + int.parse(b[1]);
    int wakeMin = int.parse(w[0]) * 60 + int.parse(w[1]);
    if (wakeMin <= bedMin) wakeMin += 24 * 60;
    return wakeMin - bedMin;
  }
}