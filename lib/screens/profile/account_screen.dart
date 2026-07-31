import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/routes/app_routes.dart';
import '../../widgets/account_widgets.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/app_header.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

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
              if (auth.isAuthenticated) ...[
                AccountTile(
                    icon: Icons.receipt_long_outlined,
                    label: 'My Orders',
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.orders)),
                AccountTile(
                    icon: Icons.person_outline,
                    label: 'Edit Profile',
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.editProfile)),
                AccountTile(
                    icon: Icons.lock_outline,
                    label: 'Change Password',
                    onTap: () => Navigator.of(context)
                        .pushNamed(AppRoutes.changePassword)),
              ],
              AccountTile(
                  icon: Icons.restaurant_menu_outlined,
                  label: 'Our Menu',
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.menu)),
              AccountTile(
                  icon: Icons.photo_library_outlined,
                  label: 'Gallery',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.gallery)),
              AccountTile(
                  icon: Icons.info_outline,
                  label: 'About Us',
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.about)),
              AccountTile(
                  icon: Icons.mail_outline,
                  label: 'Contact & Reservations',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.contact)),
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
