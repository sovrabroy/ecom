import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/theme.dart';
import 'state/session_controller.dart';
import 'ui/screens/splash_screen.dart';

/// Root widget.
///
/// [SessionController] is provided here so every screen reads the same `/me`
/// and `/settings` payloads instead of re-fetching them.
///
/// `darkTheme` is deliberately not provided and `themeMode` is pinned to light
/// so the app stays on the white + purple palette even when the phone is in
/// dark mode.
class EcoShopApp extends StatelessWidget {
  const EcoShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SessionController(),
      child: MaterialApp(
        title: 'Eco Shop',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        themeMode: ThemeMode.light,
        home: const SplashScreen(),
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
      ),
    );
  }
}
