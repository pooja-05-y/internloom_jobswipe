import 'package:flutter/material.dart';

import 'job_stack_screen.dart';
import 'my_activity_screen.dart';

/// Persistent bottom navigation shell that holds Screen 2 (Job Stack) and
/// Screen 4 (My Activity). Both children keep their own `Scaffold` /
/// `AppBar`; this shell only owns the `BottomNavigationBar` so navigating
/// between the two never rebuilds — and never loses the scroll/animation
/// state of — either screen (`IndexedStack` keeps both alive).
class HomeShell extends StatefulWidget {
  final int initialIndex;

  const HomeShell({super.key, this.initialIndex = 0});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          JobStackScreen(),
          MyActivityScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.style_outlined), selectedIcon: Icon(Icons.style), label: 'Swipe'),
          NavigationDestination(icon: Icon(Icons.work_outline), selectedIcon: Icon(Icons.work), label: 'My Activity'),
        ],
      ),
    );
  }
}
