# Indian Grill — Mobile App

A native **Flutter** mobile client for the existing **Indian Grill** WordPress /
WooCommerce restaurant website. The app is a thin client: all content, the food
menu, authentication, and orders come from the existing WordPress backend over
its REST API. **No website code is modified.**

- Backend (source of truth): `http://localhost/indian-grill` (WordPress + WooCommerce)
- Design reference: the website's child theme `redchili-cristiano` (dark + gold,
  Cinzel / Allura / system fonts)
- Flutter: stable 3.44+, Dart 3.12+, Material 3, null-safe

---

## Features

| Area | Screen(s) | Backend |
|---|---|---|
| Launch | Splash (warms session + home content) | — |
| Home | Hero, category rail, popular dishes, delivery band | `ig-app/v1/home` |
| Menu | Category tabs, search, paginated grid | `wc/store/v1/products(/categories)` |
| Dish | Product detail + quantity + add to cart | `wc/store/v1/products/{id}` |
| Cart | Edit quantities, swipe-to-remove, subtotal | local (in-memory) |
| Checkout | Contact, pickup/delivery, notes, place order | `ig-app/v1/orders` |
| Confirmation | Order summary | — |
| Orders | History list + detail (auth) | `ig-app/v1/orders(/{id})` |
| Auth | Login, register, guest checkout | `ig-app/v1/auth/*` |
| Gallery | Filterable grid + full-screen viewer | `ig-app/v1/gallery` |
| About | Info, hours, tap-to-call/map | `ig-app/v1/info` |
| Contact | Hero, intro, contact details, opening hours, map + original CF7 form (id 49) embedded inline | native + WebView of `/contact-us-2/` |
| Careers | Intro, perks, culture → original CF7 form (id 3371) in a WebView | WP page `/career/` |

> **Forms use the real Contact Form 7 forms.** Careers and Contact open the
> actual WordPress form pages in a WebView, so submissions go through the exact
> same form the website uses — including reCAPTCHA, server-side validation, CV
> file upload and email delivery. (The site runs CF7 5.0.4 with reCAPTCHA v2, so
> a headless REST POST is rejected as spam; the WebView is the faithful path.)
> Form page URLs live in `lib/core/config/app_config.dart`. Because WordPress
> issues a canonical redirect to its `WP_HOME`, point `AppConfig._override` (or
> `WP_HOME`) at a host the device can reach (LAN IP / domain) when testing on a
> physical device or Android emulator.

Every page shares a single `AppHeader` (hamburger → `AppDrawer`, **INDIAN GRILL**
wordmark, account + cart icons) and `SiteFooter`, matching the website's chrome.

Cross-cutting: connectivity-aware error handling, shimmer loaders, cached
images, empty/error/retry states, pull-to-refresh, infinite scroll, JWT
persistence in secure storage.

---

## Architecture

Clean, layered architecture with `provider` for state:

```
lib/
├── main.dart                 # composition root: build deps + providers
├── core/
│   ├── config/               # AppConfig — base URLs (auto host per platform)
│   ├── constants/            # colors (from theme CSS), strings
│   ├── models/               # Product, Category, Order, AppUser, ... (+ fromJson)
│   ├── repository/           # catalog / content / auth / order  (talk to API)
│   ├── services/             # ApiClient (Dio), StorageService, ApiException, connectivity
│   ├── providers/            # ChangeNotifiers (auth, cart, home, menu, ...)
│   ├── routes/               # AppRoutes (names) + AppRouter (onGenerateRoute)
│   ├── theme/                # AppTheme (Material 3, mirrors the site)
│   └── utils/                # Money, Validators, Launcher
├── screens/                  # one folder per feature
└── widgets/                  # reusable: ProductCard, SectionTitle, state views, ...
```

**Data flow:** `Screen → Provider → Repository → ApiClient → WordPress REST`.
Repositories return typed models; providers expose `ViewStatus` + data; screens
render loading / error / empty / success.

---

## Configuration

`lib/core/config/app_config.dart` picks the right host automatically:

| Platform | Base host |
|---|---|
| Android emulator | `http://10.0.2.2/indian-grill` |
| iOS simulator / web | `http://localhost/indian-grill` |
| Physical device / prod | set `AppConfig._override` to your LAN IP / domain |

To point at a different server (staging/production), set `_override` or replace
the `_siteBase` logic with your domain (HTTPS recommended in production).

---

## Setup & Run

```bash
cd restaurant_mobile_app
flutter pub get

# Make sure XAMPP (Apache + MySQL) is running and the IG App API plugin is active.
flutter devices
flutter run                 # pick a device
# or specific targets:
flutter run -d chrome       # web (uses localhost; CORS already enabled server-side)
flutter run -d emulator-5554
```

### Build

```bash
flutter build apk --release         # Android
flutter build ios --release         # iOS (on macOS)
flutter build web                   # Web
```

### Notes

- Android cleartext (HTTP) is enabled for local dev. For production switch the
  base URL to HTTPS and tighten the network security config.
- The food menu uses the **keyless** catalogue endpoints (no API key in the app).
- Orders are **pay-at-pickup (cash)** in v1 — no payment gateway is called.
  Creating an order fires `woocommerce_new_order`, so Clover Sync runs server-side.

---

## API reference

See [`docs/API.md`](docs/API.md) for the full endpoint catalogue (request /
response shapes) and [`docs/WORDPRESS-ANALYSIS.md`](docs/WORDPRESS-ANALYSIS.md)
for the backend analysis the app was built from.
