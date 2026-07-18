import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/app_state.dart';
import 'screens/home_shell.dart';
import 'screens/profile_setup_screen.dart';
import 'screens/welcome_screen.dart';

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

/// Decides which screen is `home`:
///  - not logged in yet → Welcome screen (every fresh `flutter run` starts
///    here, and Logout from Edit Profile sends the student back here)
///  - logged in, no profile yet → Profile Setup
///  - logged in, profile exists → HomeShell (Job Stack + My Activity)
///
/// Uses `Selector` rather than `Consumer` so this only rebuilds when
/// `isLoggedIn` or `hasProfile` actually flip — not on every swipe / apply
/// / skip elsewhere in the app. The two booleans are compared as a Dart
/// record, which has built-in value equality, so `Selector` skips rebuilds
/// when neither one changed.
class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<AppState, (bool, bool)>(
      selector: (_, appState) => (appState.isLoggedIn, appState.hasProfile),
      builder: (context, state, _) {
        final (isLoggedIn, hasProfile) = state;
        if (!isLoggedIn) return const WelcomeScreen();
        return hasProfile ? const HomeShell() : const ProfileSetupScreen();
      },
    );
  }
}

