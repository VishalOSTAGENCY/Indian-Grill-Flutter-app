import 'package:flutter/material.dart';

import '../../screens/about/about_screen.dart';
import '../../screens/auth/forgot_password_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/banquet/banquet_availability_screen.dart';
import '../../screens/banquet/banquet_menu_screen.dart';
import '../../screens/banquet/banquet_screen.dart';
import '../../screens/careers/careers_screen.dart';
import '../../screens/cart/cart_screen.dart';
import '../../screens/catering/catering_screen.dart';
import '../../screens/checkout/checkout_screen.dart';
import '../../screens/checkout/order_confirmation_screen.dart';
import '../../screens/contact/contact_screen.dart';
import '../../screens/gallery/gallery_screen.dart';
import '../../screens/menu/menu_screen.dart';
import '../../screens/menu/product_detail_screen.dart';
import '../../screens/orders/order_detail_screen.dart';
import '../../screens/orders/orders_screen.dart';
import '../../screens/profile/account_screen.dart';
import '../../screens/profile/change_password_screen.dart';
import '../../screens/profile/edit_profile_screen.dart';
import '../../screens/shell/main_shell.dart';
import '../../screens/splash/splash_screen.dart';
import '../models/order.dart';
import 'app_routes.dart';

/// Central route table. Uses `onGenerateRoute` so arguments are typed.
class AppRouter {
  AppRouter._();

  static Route<dynamic> generate(RouteSettings settings) {
    final args = settings.arguments;
    switch (settings.name) {
      case AppRoutes.splash:
        return _page(const SplashScreen(), settings);
      case AppRoutes.home:
        return _page(
          MainShell(initialIndex: args is int ? args : 0),
          settings,
        );
      case AppRoutes.menu:
        return _page(const MenuScreen(), settings);
      case AppRoutes.productDetail:
        return _page(ProductDetailScreen(arg: args), settings);
      case AppRoutes.cart:
        return _page(const CartScreen(), settings);
      case AppRoutes.checkout:
        return _page(const CheckoutScreen(), settings);
      case AppRoutes.orderConfirmation:
        return _page(
          OrderConfirmationScreen(order: args as CustomerOrder),
          settings,
        );
      case AppRoutes.orders:
        return _page(const OrdersScreen(), settings);
      case AppRoutes.orderDetail:
        return _page(OrderDetailScreen(orderId: args as int), settings);
      case AppRoutes.login:
        return _page(const LoginScreen(), settings);
      case AppRoutes.register:
        return _page(const RegisterScreen(), settings);
      case AppRoutes.forgotPassword:
        return _page(const ForgotPasswordScreen(), settings);
      case AppRoutes.gallery:
        return _page(const GalleryScreen(), settings);
      case AppRoutes.about:
        return _page(const AboutScreen(), settings);
      case AppRoutes.contact:
        return _page(const ContactScreen(), settings);
      case AppRoutes.careers:
        return _page(const CareersScreen(), settings);
      case AppRoutes.catering:
        return _page(const CateringScreen(), settings);
      case AppRoutes.banquet:
        return _page(const BanquetScreen(), settings);
      case AppRoutes.banquetMenu:
        return _page(const BanquetMenuScreen(), settings);
      case AppRoutes.banquetAvailability:
        return _page(const BanquetAvailabilityScreen(), settings);
      case AppRoutes.profile:
        return _page(const AccountScreen(), settings);
      case AppRoutes.editProfile:
        return _page(const EditProfileScreen(), settings);
      case AppRoutes.changePassword:
        return _page(const ChangePasswordScreen(), settings);
      default:
        return _page(
          const Scaffold(body: Center(child: Text('Page not found'))),
          settings,
        );
    }
  }

  static MaterialPageRoute _page(Widget child, RouteSettings settings) =>
      MaterialPageRoute(builder: (_) => child, settings: settings);
}
