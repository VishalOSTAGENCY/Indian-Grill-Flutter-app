/// User-facing copy and a few brand constants in one place.
class AppStrings {
  AppStrings._();

  static const String appName = 'Indian Grill';
  static const String tagline = 'Cakes & Curries';
  static const String address = '969 Bethlehem Pike, Montgomeryville PA';

  // Free-delivery promo — kept here so the threshold/copy is edited in one place.
  static const int freeDeliveryThreshold = 30;
  static const String freeDeliveryText =
      'Free Delivery on Order Over \$$freeDeliveryThreshold';

  // Generic error / empty messages.
  static const String genericError =
      'Something went wrong. Please try again.';
  static const String noInternet =
      'No internet connection. Check your network and retry.';
  static const String timeoutError =
      'The server took too long to respond. Please try again.';
  static const String serverError =
      'The server is temporarily unavailable. Please try again shortly.';
  static const String emptyMenu = 'No dishes here yet — check back soon.';
  static const String emptyCart = 'Your cart is empty.';
  static const String emptyOrders = 'You have no orders yet.';
  static const String emptyGallery = 'No photos to show yet.';
}
