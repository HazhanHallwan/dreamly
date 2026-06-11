import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/sleep_entry.dart';
import '../theme/app_theme.dart';

class AddSleepScreen extends StatefulWidget {
  final SleepEntry? editEntry;   // ✏️ null = new, non-null = edit mode
  const AddSleepScreen({super.key, this.editEntry});

  @override
  State<AddSleepScreen> createState() => _AddSleepScreenState();
}

class _AddSleepScreenState extends State<AddSleepScreen> {
  final _notesCtrl = TextEditingController();

  late DateTime  _date;
  late TimeOfDay _bedTime;
  late TimeOfDay _wakeTime;
  late int       _quality;
  late String    _mood;
  bool           _saving = false;

  bool get _isEditing => widget.editEntry != null;

  static const _moods = [
    ('Happy','😊'), ('Neutral','😐'), ('Tired','😴'), ('Stressed','😰'), ('Groggy','🥱'),
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.editEntry;
    if (e != null) {
      // ✏️ Pre-fill from existing entry
      final dp    = e.date.split('-');
      _date       = DateTime(int.parse(dp[0]), int.parse(dp[1]), int.parse(dp[2]));
      final bp    = e.bedTime.split(':');
      _bedTime    = TimeOfDay(hour: int.parse(bp[0]), minute: int.parse(bp[1]));
      final wp    = e.wakeTime.split(':');
      _wakeTime   = TimeOfDay(hour: int.parse(wp[0]), minute: int.parse(wp[1]));
      _quality    = e.quality;
      _mood       = e.mood;
      _notesCtrl.text = e.notes;
    } else {
      _date     = DateTime.now();
      _bedTime  = const TimeOfDay(hour: 22, minute: 30);
      _wakeTime = const TimeOfDay(hour: 7,  minute: 0);
      _quality  = 3;
      _mood     = 'Neutral';
    }
  }

  @override
  void dispose() { _notesCtrl.dispose(); super.dispose(); }

  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2,'0')}:${t.minute.toString().padLeft(2,'0')}';

  String _durationText() {
    final mins = SleepEntry.calculateDuration(_fmt(_bedTime), _fmt(_wakeTime));
    return '${mins ~/ 60}h ${mins % 60}m';
  }

  ThemeData _pickerTheme() => ThemeData.dark().copyWith(
        colorScheme: const ColorScheme.dark(
          primary: AppTheme.primaryPurple,
          onPrimary: Colors.white,
          surface: AppTheme.cardDark,
          onSurface: AppTheme.textPrimary,
        ),
      );

  Future<void> _pickDate() async {
    final p = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(data: _pickerTheme(), child: child!),
    );
    if (p != null) setState(() => _date = p);
  }

  Future<void> _pickBed() async {
    final p = await showTimePicker(
      context: context, initialTime: _bedTime,
      builder: (ctx, child) => Theme(data: _pickerTheme(), child: child!),
    );
    if (p != null) setState(() => _bedTime = p);
  }

  Future<void> _pickWake() async {
    final p = await showTimePicker(
      context: context, initialTime: _wakeTime,
      builder: (ctx, child) => Theme(data: _pickerTheme(), child: child!),
    );
    if (p != null) setState(() => _wakeTime = p);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final entry = SleepEntry(
      id:              widget.editEntry?.id,             // preserve id when editing
      date:            DateFormat('yyyy-MM-dd').format(_date),
      bedTime:         _fmt(_bedTime),
      wakeTime:        _fmt(_wakeTime),
      durationMinutes: SleepEntry.calculateDuration(_fmt(_bedTime), _fmt(_wakeTime)),
      quality:         _quality,
      mood:            _mood,
      notes:           _notesCtrl.text.trim(),
      createdAt:       widget.editEntry?.createdAt,      // preserve original timestamp
    );
    if (_isEditing) {
      await DatabaseHelper.instance.updateEntry(entry);
    } else {
      await DatabaseHelper.instance.insertEntry(entry);
    }
    if (mounted) { setState(() => _saving = false); Navigator.pop(context, true); }
  }

  Color  _qualityColor(int q) {
    const m = {5:Colors.green,4:Colors.lightGreen,3:Colors.yellow,2:Colors.orange,1:Colors.red};
    return m[q] ?? Colors.grey;
  }
  String _qualityText(int q) {
    const m = {5:'Excellent 🤩',4:'Good 😊',3:'Fair 😐',2:'Poor 😞',1:'Terrible 😫'};
    return m[q] ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? '✏️ Edit Sleep' : 'Log Sleep'),
        backgroundColor: AppTheme.backgroundDark,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        // ✏️ Show a subtle badge when editing
        actions: _isEditing
            ? [
                Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryPurple.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.lightPurple.withOpacity(0.5)),
                  ),
                  child: const Center(
                    child: Text('Editing',
                        style: TextStyle(color: AppTheme.lightPurple, fontSize: 12)),
                  ),
                )
              ]
            : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Date ──────────────────────────────────────────────────────
            _Label('📅  Date'),
            const SizedBox(height: 8),
            _Tile(
              onTap: _pickDate,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(DateFormat('EEEE, MMM d, yyyy').format(_date),
                      style: const TextStyle(
                        color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
                  const Icon(Icons.calendar_today_rounded,
                      color: AppTheme.lightPurple, size: 20),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Times ─────────────────────────────────────────────────────
            _Label('⏰  Sleep Schedule'),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: _Tile(
                  onTap: _pickBed,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Row(children: [
                      Icon(Icons.bedtime_rounded, color: AppTheme.lightPurple, size: 14),
                      SizedBox(width: 4),
                      Text('Bed Time',
                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                    ]),
                    const SizedBox(height: 6),
                    Text(_fmt(_bedTime),
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 26, fontWeight: FontWeight.bold,
                        )),
                  ]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(children: [
                  const Icon(Icons.arrow_forward_rounded,
                      color: AppTheme.textSecondary, size: 18),
                  const SizedBox(height: 2),
                  Text(_durationText(),
                      style: const TextStyle(
                        color: AppTheme.accentPurple,
                        fontWeight: FontWeight.bold, fontSize: 11,
                      )),
                ]),
              ),
              Expanded(
                child: _Tile(
                  onTap: _pickWake,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Row(children: [
                      Icon(Icons.wb_sunny_rounded, color: Colors.amber, size: 14),
                      SizedBox(width: 4),
                      Text('Wake Time',
                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                    ]),
                    const SizedBox(height: 6),
                    Text(_fmt(_wakeTime),
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 26, fontWeight: FontWeight.bold,
                        )),
                  ]),
                ),
              ),
            ]),
            const SizedBox(height: 20),

            // ── Quality ───────────────────────────────────────────────────
            _Label('⭐  Sleep Quality'),
            const SizedBox(height: 8),
            _Tile(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_qualityText(_quality),
                        style: TextStyle(
                          color: _qualityColor(_quality), fontWeight: FontWeight.w600)),
                    Row(
                      children: List.generate(5, (i) => GestureDetector(
                        onTap: () => setState(() => _quality = i + 1),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Icon(
                            i < _quality
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: i < _quality
                                ? const Color(0xFFFFD700)
                                : AppTheme.textSecondary.withOpacity(0.4),
                            size: 30,
                          ),
                        ),
                      )),
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor:   AppTheme.primaryPurple,
                    inactiveTrackColor: AppTheme.primaryPurple.withOpacity(0.2),
                    thumbColor: AppTheme.lightPurple,
                    overlayColor: AppTheme.primaryPurple.withOpacity(0.2),
                  ),
                  child: Slider(
                    value: _quality.toDouble(), min: 1, max: 5, divisions: 4,
                    onChanged: (v) => setState(() => _quality = v.toInt()),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 20),

            // ── Mood ──────────────────────────────────────────────────────
            _Label('😊  Morning Mood'),
            const SizedBox(height: 8),
            _Tile(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: _moods.map((m) {
                  final sel = _mood == m.$1;
                  return GestureDetector(
                    onTap: () => setState(() => _mood = m.$1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                      decoration: BoxDecoration(
                        color: sel
                            ? AppTheme.primaryPurple.withOpacity(0.3)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: sel ? AppTheme.lightPurple : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Column(children: [
                        Text(m.$2, style: const TextStyle(fontSize: 24)),
                        const SizedBox(height: 2),
                        Text(m.$1,
                            style: TextStyle(
                              color: sel ? AppTheme.lightPurple : AppTheme.textSecondary,
                              fontSize: 10,
                            )),
                      ]),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),

            // ── Notes ─────────────────────────────────────────────────────
            _Label('📝  Notes (optional)'),
            const SizedBox(height: 8),
            TextField(
              controller: _notesCtrl,
              maxLines: 3,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: InputDecoration(
                hintText: 'How was your sleep? Any dreams?',
                hintStyle:
                    TextStyle(color: AppTheme.textSecondary.withOpacity(0.6)),
              ),
            ),
            const SizedBox(height: 30),

            // ── Save / Update button ──────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : Icon(_isEditing ? Icons.check_rounded : Icons.save_rounded),
                label: Text(
                  _saving
                      ? (_isEditing ? 'Updating…' : 'Saving…')
                      : (_isEditing ? 'Update Entry' : 'Save Sleep Entry'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

// ── Form helper widgets ──────────────────────────────────────────────────────

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
        color: AppTheme.textPrimary, fontSize: 15, fontWeight: FontWeight.w600));
}

class _Tile extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  const _Tile({required this.child, this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primaryPurple.withOpacity(0.35)),
      ),
      child: child,
    ),
  );
}