import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/routes/app_routes.dart';
import '../../widgets/account_widgets.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/app_header.dart';

/// The "More" bottom-nav tab: account summary + the secondary destinations
/// (catering, contact, about, careers, orders).
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: const AppHeader(),
      drawer: const AppDrawer(),
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              const AccountHeader(),
              const SizedBox(height: 8),
              if (auth.isAuthenticated)
                AccountTile(
                    icon: Icons.receipt_long_outlined,
                    label: 'My Orders',
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.orders)),
              AccountTile(
                  icon: Icons.room_service_outlined,
                  label: 'Catering Enquiry',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.catering)),
              AccountTile(
                  icon: Icons.mail_outline,
                  label: 'Contact Us',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.contact)),
              AccountTile(
                  icon: Icons.info_outline,
                  label: 'About Us',
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.about)),
              AccountTile(
                  icon: Icons.work_outline,
                  label: 'Careers',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.careers)),
              const SizedBox(height: 8),
              if (auth.isAuthenticated)
                AccountTile(
                    icon: Icons.logout,
                    label: 'Sign Out',
                    danger: true,
                    onTap: () => accountSignOut(context)),
            ],
          );
        },
      ),
    );
  }
}
