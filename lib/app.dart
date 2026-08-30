import 'package:flutter/material.dart';

import 'core/theme/theme.dart';
import 'ui/screens/home_screen.dart';

/// Root widget.
///
/// `darkTheme` is deliberately not provided and `themeMode` is pinned to light
/// so the app stays on the white + purple palette even when the phone is in
/// dark mode.
class EcoShopApp extends StatelessWidget {
  const EcoShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Eco Shop',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
      home: const HomeScreen(),
      builder: (context, child) {
        // Keep typography predictable regardless of the system font scale,
        // while still respecting accessibility within a sane range.
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: media.textScaler.clamp(
              minScaleFactor: 0.9,
              maxScaleFactor: 1.2,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
