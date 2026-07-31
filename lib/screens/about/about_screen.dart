import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/models/restaurant_info.dart';
import '../../core/providers/info_provider.dart';
import '../../core/providers/view_state.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/launcher.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/app_header.dart';
import '../../widgets/section_title.dart';
import '../../widgets/state_views.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => context.read<InfoProvider>().load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: const AppHeader(),
      drawer: const AppDrawer(),
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
      body: Consumer<InfoProvider>(
        builder: (context, provider, _) {
          if (provider.status.isLoading && provider.info == null) {
            return const LoadingView();
          }
          if (provider.info == null) {
            return ErrorView(
              message: provider.error ?? AppStrings.genericError,
              onRetry: () => provider.load(refresh: true),
            );
          }
          final info = provider.info!;
          return ListView(
            children: [
              _Banner(info: info),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const SectionTitle(
                        eyebrow: 'Our Story', title: 'Welcome to Indian Grill'),
                    const SizedBox(height: 16),
                    const Text(
                      'Indian Grill brings authentic Indian flavours — from rich '
                      'curries and sizzling tandoor to fresh dosas and celebration '
                      'cakes — to Montgomeryville. Every dish is prepared with '
                      'care, using time-honoured recipes and fresh ingredients.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: AppColors.textMuted, height: 1.6, fontSize: 15),
                    ),
                    const SizedBox(height: 28),
                    _ContactCard(info: info),
                    const SizedBox(height: 16),
                    if (info.hours.isNotEmpty) _HoursCard(info: info),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.event_available, size: 18),
                        label: const Text('CONTACT / RESERVE'),
                        onPressed: () => Navigator.of(context)
                            .pushNamed(AppRoutes.contact),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.info});
  final RestaurantInfo info;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bgDark,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 22),
      child: Column(
        children: [
          Text(info.name,
              style: AppTheme.heading(
                  fontSize: 26, color: AppColors.textOnDark, letterSpacing: 2)),
          Text(info.tagline, style: AppTheme.script(fontSize: 24)),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.info});
  final RestaurantInfo info;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      ),
      child: Column(
        children: [
          if (info.addressLine.isNotEmpty)
            _row(Icons.location_on_outlined, info.addressLine,
                () => Launcher.maps(info.addressLine)),
          if (info.phone.isNotEmpty)
            _row(Icons.phone_outlined, info.phone,
                () => Launcher.call(info.phone)),
          if (info.email.isNotEmpty)
            _row(Icons.email_outlined, info.email,
                () => Launcher.email(info.email)),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String text, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Icon(icon, color: AppColors.goldDeep, size: 22),
              const SizedBox(width: 14),
              Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
              const Icon(Icons.chevron_right, color: AppColors.textMuted),
            ],
          ),
        ),
      );
}

class _HoursCard extends StatelessWidget {
  const _HoursCard({required this.info});
  final RestaurantInfo info;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.schedule, color: AppColors.goldDeep, size: 20),
              const SizedBox(width: 10),
              Text('Opening Hours', style: AppTheme.heading(fontSize: 16)),
            ],
          ),
          const SizedBox(height: 12),
          ...info.hours.map((e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(e.key,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(e.value,
                        style: const TextStyle(color: AppColors.textMuted)),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
