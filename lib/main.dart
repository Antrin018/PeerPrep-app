import 'package:flutter/material.dart';
import 'screens/onboarding.dart';
import 'theme/app_theme.dart';

// ponytail: ValueNotifier instead of provider — enough for a mock-data app.
final themeMode = ValueNotifier(ThemeMode.light); // light-first

void main() => runApp(const PeerPrepApp());

class PeerPrepApp extends StatelessWidget {
  const PeerPrepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: themeMode,
      builder: (context, mode, child) => MaterialApp(
        title: 'PeerPrep',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: mode,
        home: const OnboardingFlow(),
      ),
    );
  }
}
