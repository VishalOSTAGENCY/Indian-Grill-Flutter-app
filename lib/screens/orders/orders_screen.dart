import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/models/order.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/orders_provider.dart';
import '../../core/providers/view_state.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/app_header.dart';
import '../../widgets/state_views.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.read<AuthProvider>().isAuthenticated) {
        context.read<OrdersProvider>().load();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final pos = _scroll.position;
    if (pos.pixels >= pos.maxScrollExtent - 300) {
      context.read<OrdersProvider>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    // Reload after an in-place sign-in (initState only fires once on mount).
    if (auth.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final orders = context.read<OrdersProvider>();
        if (orders.status == ViewStatus.idle && orders.orders.isEmpty) {
          orders.load();
        }
      });
    }
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: const AppHeader(),
      drawer: const AppDrawer(),
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
      body: !auth.isAuthenticated
          ? EmptyView(
              message: 'Sign in to view your order history.',
              icon: Icons.lock_outline,
              action: ElevatedButton(
                onPressed: () => Navigator.of(context).pushNamed(AppRoutes.login),
                child: const Text('SIGN IN'),
              ),
            )
          : Consumer<OrdersProvider>(
              builder: (context, provider, _) {
                if (provider.status.isLoading && provider.orders.isEmpty) {
                  return const LoadingView();
                }
                if (provider.status.isError && provider.orders.isEmpty) {
                  return ErrorView(
                    message: provider.error ?? AppStrings.genericError,
                    onRetry: () => provider.load(refresh: true),
                  );
                }
                if (provider.orders.isEmpty) {
                  return const EmptyView(
                    message: AppStrings.emptyOrders,
                    icon: Icons.receipt_long_outlined,
                  );
                }
                // If the first page doesn't fill the viewport, _onScroll never
                // fires — auto-advance so the footer spinner can't get stuck.
                if (provider.hasMore && !provider.loadingMore) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted || !_scroll.hasClients) return;
                    if (_scroll.position.maxScrollExtent == 0) {
                      context.read<OrdersProvider>().loadMore();
                    }
                  });
                }
                return RefreshIndicator(
                  color: AppColors.gold,
                  onRefresh: () => provider.load(refresh: true),
                  child: ListView.separated(
                    controller: _scroll,
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.orders.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      if (i == provider.orders.length) {
                        return _PaginationFooter(provider: provider);
                      }
                      return _OrderCard(order: provider.orders[i]);
                    },
                  ),
                );
              },
            ),
    );
  }
}

/// Footer under the orders list: a spinner while more pages load, or an
/// error + Retry if a page fails, or nothing when the list is complete.
class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter({required this.provider});
  final OrdersProvider provider;

  @override
  Widget build(BuildContext context) {
    if (provider.loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text(
              provider.loadMoreError!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: provider.loadMore,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (provider.loadingMore || provider.hasMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(
                strokeWidth: 2, color: AppColors.gold),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
  final CustomerOrder order;

  @override
  Widget build(BuildContext context) {
    final date = order.dateCreated != null
        ? DateFormat('MMM d, y · h:mm a').format(order.dateCreated!.toLocal())
        : '';
    return InkWell(
      onTap: () => Navigator.of(context)
          .pushNamed(AppRoutes.orderDetail, arguments: order.id),
      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Order #${order.number}',
                    style: AppTheme.heading(fontSize: 16)),
                _StatusChip(status: order.statusLabel),
              ],
            ),
            if (date.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(date, style: const TextStyle(
                  color: AppColors.textMuted, fontSize: 12)),
            ],
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${order.items.length} item(s) · ${order.orderType}',
                    style: const TextStyle(color: AppColors.textMuted)),
                Text(order.formattedTotal,
                    style: AppTheme.heading(
                        fontSize: 16,
                        color: AppColors.goldDeep,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(status,
          style: const TextStyle(
              color: AppColors.goldDeep,
              fontSize: 12,
              fontWeight: FontWeight.w700)),
    );
  }
}
