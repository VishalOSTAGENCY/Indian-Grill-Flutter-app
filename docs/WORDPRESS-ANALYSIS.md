# WordPress Backend Analysis (Phase 1)

This document records the analysis of the existing WordPress site that the
Flutter app was built against. The site is the **single source of truth**; the
app does not modify it.

## Site

- **Platform:** WordPress + WooCommerce **3.4.8** (legacy — no Store API cart/checkout)
- **Active theme:** child theme `redchili-cristiano` (parent `redchili`)
- **Local URL:** `http://localhost/indian-grill`  (DB `indiangrill`, prefix `wp_`)
- **Brand:** Indian Grill — "Cakes & Curries", 969 Bethlehem Pike, Montgomeryville PA
- **POS:** Clover (sandbox) via `ig-clover-sync`; new orders sync automatically.

## Relevant plugins

| Plugin | Role for the app |
|---|---|
| WooCommerce | Products = the **food menu**; orders |
| `ig-app-api` (custom) | App REST API: auth (JWT), orders, info, gallery, home, enquiry |
| `ig-app-catalogue-api` (mu-plugin) | Keyless catalogue (`wc/store/v1`) — products & categories |
| `ig-clover-sync` | Pushes new WooCommerce orders to Clover POS |
| `simple-jwt-login` | Alt JWT provider (app uses ig-app's self-contained JWT) |

## Design system (from `style.css` CSS variables)

| Token | Value |
|---|---|
| Background dark / darker / soft | `#1B2024` / `#14181B` / `#22282D` |
| Gold / soft / deep | `#D1A054` / `#E4BE7D` / `#B6843B` |
| Surface / alt | `#FFFFFF` / `#F5F5F5` |
| Text / muted / on-dark | `#1B2024` / `#6B6F73` / `#F4EFE6` |
| Heading font | Cinzel / Playfair Display |
| Script font (eyebrows) | Allura / Great Vibes |
| Body font | system sans |
| Card radius / pill | 6px / 999px |

These are reproduced 1:1 in `lib/core/constants/app_colors.dart` and
`lib/core/theme/app_theme.dart`.

## Home page structure (`template-home.php`)

1. Hero — full-bleed image, gold script eyebrow (address), Cinzel title, CTA "Order Online"
2. Order strip — circular category tiles, horizontally scrollable on mobile
3. Weekday Lunch Delight band
4. Featured dishes / Our Menu (price list)
5. Free Delivery dark band (script type)
6. Favorite Delivery — product cards with Add to Cart
7. Testimonials (4-up)
8. Map band → footer "Lunch Time" bar

The app reproduces the mobile-relevant sections (hero, category rail, delivery
band, popular dishes) and routes category tiles into the Menu screen.

## Catalogue shape (`wc/store/v1/products`)

```json
{ "id": 1791, "name": "GOAT PALAK", "description": "...", "short_description": "...",
  "images": [{ "src": "..." }],
  "prices": { "price": "1599", "currency_minor_unit": 2, "currency_symbol": "$" },
  "is_in_stock": true, "categories": [{ "id": 64 }] }
```

- Prices are **minor-unit strings** (`"1599"` → `$15.99`). Handled by `lib/core/utils/money.dart`.
- Pagination via `X-WP-Total` / `X-WP-TotalPages` headers.
- Real categories (with counts): Main Course (32), Quick Bites (22), Indo Chinese
  (14), Dosas (13), Barbie Cakes (10), Breads (9), Drinks (8), Biryanis,
  Cakes / Birthday / Wedding, etc.

## Feature ↔ endpoint inventory

| Website feature | App screen | Endpoint |
|---|---|---|
| Menu / categories | Menu | `wc/store/v1/products`, `/categories`, `/{id}` |
| Home sections | Home | `ig-app/v1/home`, `/info` |
| Cart & ordering | Cart, Checkout | local cart → `ig-app/v1/orders` |
| Order history | Orders | `ig-app/v1/orders`, `/{id}` |
| Account | Login/Register/Account | `ig-app/v1/auth/*` |
| Gallery | Gallery | `ig-app/v1/gallery` |
| Contact / reservation / catering | Contact | `ig-app/v1/enquiry` |

## Gaps / decisions

- **No new server code was required** — the `ig-app/v1` + `wc/store/v1` surface
  already covers every app screen, so no custom endpoints were added.
- **Payments**: out of scope for v1 (pay-at-pickup), matching the server's design.
- **Cart** is client-side because WooCommerce 3.4.8 has no Store API cart; the
  full cart is submitted at checkout via `ig-app/v1/orders`.
