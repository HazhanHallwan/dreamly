import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/sleep_entry.dart';
import '../theme/app_theme.dart';
import '../widgets/sleep_card.dart';
import 'add_sleep_screen.dart';

class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key});

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  List<SleepEntry> _entries = [];
  bool             _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final entries = await DatabaseHelper.instance.getAllEntries();
    if (mounted) setState(() { _entries = entries; _loading = false; });
  }

  Future<void> _delete(int id) async {
    await DatabaseHelper.instance.deleteEntry(id);
    await _load();
  }

  // ✏️ Open AddSleepScreen in edit mode
  Future<void> _edit(SleepEntry entry) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddSleepScreen(editEntry: entry)),
    );
    if (result == true) await _load();
  }

  void _confirmDelete(BuildContext ctx, int id) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Entry'),
        content: const Text('Remove this sleep entry permanently?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () { Navigator.pop(ctx); _delete(id); },
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sleep History'),
        backgroundColor: AppTheme.backgroundDark,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: _entries.isEmpty
                  ? const SizedBox()
                  : Text('${_entries.length} entries',
                      style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 13)),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _entries.isEmpty
              ? _emptyState()
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 100),
                  itemCount: _entries.length,
                  itemBuilder: (ctx, i) {
                    final entry = _entries[i];
                    return Dismissible(
                      key: Key('entry_${entry.id}'),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => _delete(entry.id!),
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.redAccent.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.delete_rounded, color: Colors.white, size: 26),
                            SizedBox(height: 2),
                            Text('Delete',
                                style: TextStyle(color: Colors.white, fontSize: 11)),
                          ],
                        ),
                      ),
                      child: SleepCard(
                        entry: entry,
                        onEdit:   () => _edit(entry),                          // ✏️
                        onDelete: () => _confirmDelete(context, entry.id!),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _emptyState() => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: const [
      Icon(Icons.history_rounded, size: 64, color: AppTheme.textSecondary),
      SizedBox(height: 16),
      Text('No history yet',
          style: TextStyle(color: AppTheme.textPrimary, fontSize: 20,
              fontWeight: FontWeight.w600)),
      SizedBox(height: 8),
      Text('Log sleep entries to see your history here',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppTheme.textSecondary)),
    ]),
  );
}