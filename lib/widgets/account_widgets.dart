import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/cart_provider.dart';
import '../core/providers/orders_provider.dart';
import '../core/routes/app_routes.dart';
import '../core/theme/app_theme.dart';

/// Sign out and reset all per-user state (orders + cart) so nothing leaks into
/// the next session on a shared device.
void accountSignOut(BuildContext context) {
  context.read<AuthProvider>().logout();
  context.read<OrdersProvider>().clear();
  context.read<CartProvider>().clear();
}

/// Shared account header used by the Account screen and the "More" tab:
/// avatar + name/email when signed in, or Guest + a sign-in button.
class AccountHeader extends StatelessWidget {
  const AccountHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return Container(
      width: double.infinity,
      color: AppColors.bgDark,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        children: [
          CircleAvatar(
            radius: 38,
            backgroundColor: AppColors.gold.withValues(alpha: 0.18),
            child: Icon(
              user != null ? Icons.person : Icons.person_outline,
              color: AppColors.gold,
              size: 40,
            ),
          ),
          const SizedBox(height: 12),
          if (user != null) ...[
            Text(user.displayName,
                style:
                    AppTheme.heading(fontSize: 20, color: AppColors.textOnDark)),
            const SizedBox(height: 4),
            Text(user.email,
                style: TextStyle(
                    color: AppColors.textOnDark.withValues(alpha: 0.7))),
          ] else ...[
            Text('Guest',
                style:
                    AppTheme.heading(fontSize: 20, color: AppColors.textOnDark)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.login),
              child: const Text('SIGN IN / REGISTER'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Shared list row for the account / more screens.
class AccountTile extends StatelessWidget {
  const AccountTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.error : AppColors.text;
    return ListTile(
      leading: Icon(icon, color: danger ? AppColors.error : AppColors.goldDeep),
      title: Text(label,
          style: AppTheme.heading(
              fontSize: 15, color: color, fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
      onTap: onTap,
    );
  }
}
