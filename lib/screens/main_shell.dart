import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/app_provider.dart';
import 'focus_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'stats_screen.dart';
import 'tasks_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  int _lastToastSeen = 0;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final theme = app.theme;

    if (app.toastCounter != _lastToastSeen && app.lastToastMessage != null) {
      _lastToastSeen = app.toastCounter;
      final msg = app.lastToastMessage!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              msg,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            backgroundColor: theme.surface2,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: theme.accent),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      });
    }

    final screens = [
      HomeScreen(onNavigateTab: (i) => setState(() => _index = i)),
      const TasksScreen(),
      const FocusScreen(),
      const StatsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: theme.bg,
      body: SafeArea(child: screens[_index]),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.surface,
          border: Border(top: BorderSide(color: theme.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          backgroundColor: Colors.transparent,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: theme.accent,
          unselectedItemColor: theme.muted,
          selectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.w800, fontSize: 11),
          unselectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.w600, fontSize: 10),
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded), label: 'الرئيسية'),
            BottomNavigationBarItem(
                icon: Icon(Icons.check_box_rounded), label: 'المهام'),
            BottomNavigationBarItem(
                icon: Icon(Icons.timer_rounded), label: 'التركيز'),
            BottomNavigationBarItem(
                icon: Icon(Icons.bar_chart_rounded), label: 'إحصائيات'),
            BottomNavigationBarItem(
                icon: Icon(Icons.person_rounded), label: 'حسابي'),
          ],
        ),
      ),
    );
  }
}
