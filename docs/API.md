# API Reference (as consumed by the app)

All app-specific endpoints live under **`ig-app/v1`** and return the envelope:

```json
{ "success": true, "message": "OK", "data": { ... } }
```

The food menu uses the keyless **`wc/store/v1`** catalogue (plain JSON, no
envelope). Base URL = `<site>/wp-json`, e.g. `http://localhost/indian-grill/wp-json`.

JWT goes in `Authorization: Bearer <token>`. Guest checkout is allowed.

---

## Auth — `ig-app/v1/auth`

| Method | Path | Auth | Body | Returns |
|---|---|---|---|---|
| POST | `/auth/register` | — | `email, password, first_name?, last_name?, phone?` | `{ token, user }` |
| POST | `/auth/login` | — | `username`/`email`, `password` | `{ token, user }` |
| GET | `/auth/validate` | Bearer | — | `{ user }` |
| POST | `/auth/refresh` | Bearer | — | `{ token, user }` |

`user`: `{ id, username, email, first_name, last_name, phone, role }`
→ `lib/core/models/user.dart`, `lib/core/repository/auth_repository.dart`.

---

## Orders — `ig-app/v1/orders`

| Method | Path | Auth | Notes |
|---|---|---|---|
| POST | `/orders` | guest or Bearer | Create order from cart |
| GET | `/orders?page&per_page` | Bearer | History summaries |
| GET | `/orders/{id}` | Bearer | Full order |
| POST | `/orders/{id}/reorder` | Bearer | Items to re-add (not yet surfaced in UI) |

**Create body**
```json
{
  "items": [{ "product_id": 123, "quantity": 2 }],
  "customer": { "first_name": "John", "last_name": "Doe", "email": "j@x.com", "phone": "5551234" },
  "order_type": "pickup",            // or "delivery" (+ "address")
  "notes": "Extra napkins"
}
```
Amounts in responses are major-unit numbers. Payment = "Pay at Pickup (Cash)".
→ `lib/core/models/order.dart`, `lib/core/repository/order_repository.dart`.

---

## Content — `ig-app/v1`

| Method | Path | Returns |
|---|---|---|
| GET | `/home` | `{ banner, categories[], popular[] }` |
| GET | `/info` | name, tagline, email, phone, address, hours, socials, map, logo |
| GET | `/gallery?category=` | `{ categories[], images[] }` |
| POST | `/enquiry` | `type, name, email?/phone?, message?, preferred_date?, party_size?` |

→ `lib/core/repository/content_repository.dart`,
`lib/core/models/{home_data,restaurant_info,gallery_item}.dart`.

Note: `/home` `popular[].price` is a **major-unit number** (`2` = $2.00), unlike
the catalogue's minor-unit strings.

---

## Catalogue (food menu) — `wc/store/v1`

| Method | Path | Notes |
|---|---|---|
| GET | `/products?category&search&page&per_page` | Array; pagination via `X-WP-Total` / `X-WP-TotalPages` |
| GET | `/products/categories?per_page=100` | Array of `{ id, name, slug, image, count }` |
| GET | `/products/{id}` | Single product |

Product prices are **minor-unit strings** + `currency_minor_unit` + `currency_symbol`.
→ `lib/core/models/{product,category}.dart`, `lib/core/repository/catalog_repository.dart`.

---

## Error handling

`ApiClient` validates the envelope (`success:false` → throws) and `ApiException`
maps Dio errors to friendly messages (no internet, timeout, 5xx, server message).
HTTP status meanings follow the server README: `400` bad input, `401`
unauthenticated, `404` not found/owned, `409` email exists, `422` no purchasable
items, `503` store unavailable.
