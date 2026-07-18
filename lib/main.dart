import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/app_state.dart';
import 'screens/home_shell.dart';
import 'screens/profile_setup_screen.dart';

void main() {
  runApp(const JobSwipeApp());
}

class JobSwipeApp extends StatelessWidget {
  const JobSwipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp(
        title: 'InternLoom JobSwipe',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.deepPurple,
          useMaterial3: true,
          appBarTheme: const AppBarTheme(centerTitle: false, elevation: 0),
        ),
        home: const AppRoot(),
      ),
    );
  }
}

/// Decides which screen is `home`: Profile Setup on first launch (no
/// profile yet), or the HomeShell (Job Stack + My Activity) once a profile
/// exists. Uses `Selector` rather than `Consumer` so this only rebuilds
/// when `hasProfile` actually flips — not on every swipe / apply / skip
/// elsewhere in the app.
class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<AppState, bool>(
      selector: (_, appState) => appState.hasProfile,
      builder: (context, hasProfile, _) {
        return hasProfile ? const HomeShell() : const ProfileSetupScreen();
      },
    );
  }
}
