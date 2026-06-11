import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'add_sleep_screen.dart';
import 'history_tab.dart';
import 'home_tab.dart';
import 'stats_tab.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index      = 0;
  int _refreshKey = 0;   // incremented after every new entry → forces tab rebuild

  Future<void> _addSleep() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddSleepScreen()),
    );
    if (result == true) setState(() => _refreshKey++);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps offscreen tabs alive; changing widget keys forces rebuild
      body: IndexedStack(
        index: _index,
        children: [
          HomeTab    (key: ValueKey('home_$_refreshKey')),
          HistoryTab (key: ValueKey('hist_$_refreshKey')),
          StatsTab   (key: ValueKey('stat_$_refreshKey')),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addSleep,
        backgroundColor: AppTheme.primaryPurple,
        tooltip: 'Log Sleep',
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        backgroundColor: AppTheme.surfaceDark,
        selectedItemColor:   AppTheme.lightPurple,
        unselectedItemColor: AppTheme.textSecondary,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle:   const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded),       label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.history_rounded),    label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded),  label: 'Stats'),
        ],
      ),
    );
  }
}