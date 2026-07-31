import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/models/order.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';

/// Success screen shown after an order is placed.
class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({super.key, required this.order});

  final CustomerOrder order;

  @override
  Widget build(BuildContext context) {
    final isAuth = context.read<AuthProvider>().isAuthenticated;
    return PopScope(
      // After a completed order, the hardware back button should go home,
      // not back to the checkout/payment screen.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.of(context)
            .pushNamedAndRemoveUntil(AppRoutes.home, (r) => false);
      },
      child: Scaffold(
        backgroundColor: AppColors.bgDark,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      children: [
                        const Spacer(),
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.gold.withValues(alpha: 0.15),
                  border: Border.all(color: AppColors.gold, width: 2),
                ),
                child: const Icon(Icons.check, color: AppColors.gold, size: 52),
              ),
              const SizedBox(height: 24),
              Text(
                'Thank You!',
                style: AppTheme.script(fontSize: 40, color: AppColors.gold),
              ),
              const SizedBox(height: 8),
              Text(
                'Your order #${order.number} is confirmed',
                textAlign: TextAlign.center,
                style: AppTheme.heading(
                    fontSize: 18, color: AppColors.textOnDark),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.bgSoft,
                  borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                  border: Border.all(color: AppColors.borderSoft),
                ),
                child: Column(
                  children: [
                    _row('Status', order.statusLabel),
                    _row('Type', order.orderType == 'delivery' ? 'Delivery' : 'Pickup'),
                    _row('Payment', order.paymentMethod),
                    const Divider(color: AppColors.borderSoft),
                    _row('Total', order.formattedTotal, emphasize: true),
                  ],
                ),
              ),
              if (!isAuth) ...[
                const SizedBox(height: 12),
                Text(
                  'A confirmation has been emailed to you. Create an account '
                  'to track this order and reorder faster.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: AppColors.textOnDark.withValues(alpha: 0.7),
                      fontSize: 13,
                      height: 1.5),
                ),
              ],
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isAuth
                      ? () => Navigator.of(context).pushNamedAndRemoveUntil(
                            AppRoutes.orders,
                            (r) => r.settings.name == AppRoutes.home,
                          )
                      : () =>
                          Navigator.of(context).pushNamed(AppRoutes.register),
                  child: Text(
                      isAuth ? 'VIEW MY ORDERS' : 'CREATE ACCOUNT TO TRACK'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRoutes.home,
                    (r) => false,
                  ),
                  child: const Text('BACK TO HOME'),
                ),
              ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool emphasize = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(color: AppColors.textOnDark.withValues(alpha: 0.7))),
          Text(
            value,
            style: emphasize
                ? AppTheme.heading(fontSize: 18, color: AppColors.gold, fontWeight: FontWeight.w700)
                : const TextStyle(color: AppColors.textOnDark, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
