import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/theme.dart';
import '../../state/session_controller.dart';
import 'shell_screen.dart';

/// First frame: boots the session (shop settings + stored token check) and then
/// hands over to the shell. Browsing does not require an account, so a signed
/// out user lands on Home too.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  Future<void> _boot() async {
    final session = context.read<SessionController>();
    // Keep the brand mark visible for a moment even on a fast connection, so
    // the launch does not flash.
    await Future.wait([
      session.boot(),
      Future<void>.delayed(const Duration(milliseconds: 900)),
    ]);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const ShellScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shopName = context.select<SessionController, String?>(
      (s) => s.shop?.name,
    );

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.heroWash),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 86,
                width: 86,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: AppRadius.rLg,
                  boxShadow: AppShadows.raised,
                ),
                child: const Icon(
                  Icons.shopping_bag_rounded,
                  color: AppColors.white,
                  size: 42,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(shopName ?? 'Eco Shop', style: AppType.h1),
              const SizedBox(height: AppSpacing.xxs),
              Text('শপিং করুন সহজেই', style: AppType.bodySmall),
              const SizedBox(height: AppSpacing.xl),
              const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2.2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
