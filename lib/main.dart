import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_colors.dart';
import 'core/constants/app_strings.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/cart_provider.dart';
import 'core/providers/gallery_provider.dart';
import 'core/providers/home_provider.dart';
import 'core/providers/info_provider.dart';
import 'core/providers/menu_provider.dart';
import 'core/providers/orders_provider.dart';
import 'core/repository/auth_repository.dart';
import 'core/repository/catalog_repository.dart';
import 'core/repository/content_repository.dart';
import 'core/repository/order_repository.dart';
import 'core/routes/app_router.dart';
import 'core/routes/app_routes.dart';
import 'core/services/api_client.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  // Run inside a guarded zone so uncaught async errors don't crash silently.
  runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Phone UI is portrait-first; lock orientation to avoid cramped landscape.
    await SystemChrome.setPreferredOrientations(
        const [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);

    // In release, replace the raw red error screen with a friendly fallback.
    // In debug, keep Flutter's detailed error widget.
    ErrorWidget.builder = (FlutterErrorDetails details) =>
        kReleaseMode ? const _FriendlyErrorWidget() : ErrorWidget(details.exception);

    // Route framework errors through the standard presenter (hook a crash
    // reporter here later if desired).
    FlutterError.onError = FlutterError.presentError;

    // Build the dependency graph once at startup.
    final storage = await StorageService.create();
    final api = ApiClient(storage);

    final catalogRepo = CatalogRepository(api);
    final contentRepo = ContentRepository(api);
    final authRepo = AuthRepository(api, storage);
    final orderRepo = OrderRepository(api);

    runApp(IndianGrillApp(
      catalogRepo: catalogRepo,
      contentRepo: contentRepo,
      authRepo: authRepo,
      orderRepo: orderRepo,
      storage: storage,
    ));
  }, (Object error, StackTrace stack) {
    // Uncaught async/zone errors land here.
    debugPrint('Uncaught zone error: $error\n$stack');
  });
}

/// Friendly full-screen fallback shown (in release) when a widget fails to
/// build, instead of Flutter's raw error screen. Built without Material
/// ancestors so it renders even if the failure is high in the tree.
class _FriendlyErrorWidget extends StatelessWidget {
  const _FriendlyErrorWidget();

  @override
  Widget build(BuildContext context) {
    return const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: AppColors.bgDark,
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, color: AppColors.gold, size: 44),
                SizedBox(height: 12),
                Text(
                  'Something went wrong',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: AppColors.textOnDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 6),
                Text(
                  'Please try again in a moment.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class IndianGrillApp extends StatelessWidget {
  const IndianGrillApp({
    super.key,
    required this.catalogRepo,
    required this.contentRepo,
    required this.authRepo,
    required this.orderRepo,
    required this.storage,
  });

  final CatalogRepository catalogRepo;
  final ContentRepository contentRepo;
  final AuthRepository authRepo;
  final OrderRepository orderRepo;
  final StorageService storage;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Repositories exposed for screens that need direct access
        // (product detail, checkout, order detail, contact form).
        Provider.value(value: catalogRepo),
        Provider.value(value: contentRepo),
        Provider.value(value: orderRepo),

        // State holders.
        ChangeNotifierProvider(create: (_) => AuthProvider(authRepo)),
        ChangeNotifierProvider(create: (_) => CartProvider(storage)),
        ChangeNotifierProvider(create: (_) => HomeProvider(contentRepo, catalogRepo)),
        // Food menu — cakes are excluded here (they have their own "Our Cakes" tab).
        ChangeNotifierProvider(
          create: (_) =>
              MenuProvider(catalogRepo)..hiddenSlugs = MenuProvider.cakeCategorySlugs,
        ),
        ChangeNotifierProvider(create: (_) => InfoProvider(contentRepo)),
        ChangeNotifierProvider(create: (_) => GalleryProvider(contentRepo)),
        ChangeNotifierProvider(create: (_) => OrdersProvider(orderRepo)),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        initialRoute: AppRoutes.splash,
        onGenerateRoute: AppRouter.generate,
        // Clamp OS font scaling so fixed-height cards/heroes can't overflow at
        // extreme accessibility text sizes.
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          return MediaQuery(
            data: mq.copyWith(
                textScaler: mq.textScaler.clamp(maxScaleFactor: 1.3)),
            child: child!,
          );
        },
      ),
    );
  }
}
