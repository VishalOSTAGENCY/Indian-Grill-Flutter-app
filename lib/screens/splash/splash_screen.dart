import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/home_provider.dart';
import '../../core/providers/info_provider.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';

/// Branded splash; warms up the session + home content, then routes to the shell.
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
    // Fire content loads in the background — each screen shows its own
    // loading/error state, so we must NOT block the splash on them.
    context.read<HomeProvider>().load();
    context.read<InfoProvider>().load();
    final bootstrap = context.read<AuthProvider>().bootstrap();

    // Guarantee a short brand moment, give session bootstrap a head start, but
    // hard-cap the splash at ~3s so a slow/stalled network can't strand it.
    final minSplash = Future<void>.delayed(const Duration(milliseconds: 1200));
    try {
      await Future.any([
        bootstrap,
        Future<void>.delayed(const Duration(seconds: 3)),
      ]);
    } catch (_) {
      // bootstrap already swallows its own errors; guard anyway.
    }
    await minSplash;

    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.gold, width: 2),
              ),
              child: const Icon(
                Icons.restaurant,
                color: AppColors.gold,
                size: 44,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              AppStrings.appName,
              style: AppTheme.heading(
                fontSize: 30,
                color: AppColors.textOnDark,
                letterSpacing: 3,
              ),
            ),
            const SizedBox(height: 4),
            Text(AppStrings.tagline, style: AppTheme.script(fontSize: 28)),
            const SizedBox(height: 40),
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: AppColors.gold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
