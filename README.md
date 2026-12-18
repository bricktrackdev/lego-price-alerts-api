<p align="center">
  <a href="https://www.bricktrack.dev"><img src="images/banner.png" alt="LEGO Price Alerts API by BrickTrack" width="100%"></a>
</p>

# LEGO Price Alerts API

[![Get API key](https://img.shields.io/badge/BrickTrack-Get%20an%20API%20key-111827)](https://www.bricktrack.dev/signup) [![API docs](https://img.shields.io/badge/Docs-API%20reference-0EA5E9)](https://www.bricktrack.dev/docs) [![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

The **BrickTrack LEGO Price Alerts API** adds a LEGO set with a target price and changes its alerts later. BrickTrack emails the account owner when the price drops, reaches the target or the set is back in stock.

- **Track a Set with a Target Price** — Adds a set number or a LEGO link to your watchlist.
- **Change Alerts** — Target price, drop alerts, check interval, or pause.

Use it to add LEGO price alerts to your own product, for buying decisions or to watch restocks.

| Endpoint | Request | Cost |
|---|---|---|
| [Track a Set with a Target Price](#track-a-set-with-a-target-price) | `POST /products` | 1 credit per price check |
| [Change Alerts](#change-alerts) | `PATCH /products/{id}` | No credit |

## Table of contents

- [How it works](#how-it-works)
- [Track a Set with a Target Price](#track-a-set-with-a-target-price)
- [Change Alerts](#change-alerts)
- [Code examples in other languages](#code-examples-in-other-languages)
- [Use cases](#use-cases)
- [Why BrickTrack?](#why-bricktrack)
- [FAQ](#faq)
- [Official SDKs](#official-sdks)
- [Related repositories](#related-repositories)
- [Support](#support)

## How it works

1. **[Create a BrickTrack account](https://www.bricktrack.dev/signup)** and copy your API key from [your account](https://www.bricktrack.dev/app#api).
2. **Call `https://www.bricktrack.dev/api/v1`** with the header `Authorization: Bearer YOUR_API_KEY`.
3. **Use the result** in your app, or let BrickTrack email you when a price moves.

```bash
export BRICKTRACK_API_KEY="your-api-key"
pip install requests        # Python
# TypeScript: Node.js 18+ (native fetch), run with `npx tsx file.ts`
```

## Track a Set with a Target Price

Adds a set number or a LEGO link to your watchlist. The first check runs in the background within seconds (checking is true until then): poll GET /products/{id}, or send wait: true to get the answer once it's done (up to 45 seconds). Each price check of a tracked product costs 1 credit; a product checked daily uses about 30 credits a month. Each alert email costs 60 credits on the free plan, 20 with credit packs, 10 on Starter, 3 on Pro, 1 on Business; without enough credits, the alert isn't sent. Without credits the product is added and its first check waits. What LEGO answers shows on the product (last_error), never as an error here. Adding a product you already track returns it unchanged, with status 200.

`POST https://www.bricktrack.dev/api/v1/products` · **1 credit per price check** · [API reference](https://www.bricktrack.dev/docs)

### Request parameters

| Parameter | In | Type | Required | Description |
|---|---|---|---|---|
| `product` | body | string | ✅ | set number (75192) or LEGO product link. |
| `marketplace` | body | string (`com`, `co.uk`, `de`, `fr`) | — | LEGO store, e.g. com for lego.com/en-us. A product link sets it on its own. |
| `target_price` | body | number | — | Email the owner when the price goes at or below this amount (on the free plan, for the first 5 products with an alert). null removes it. |
| `interval_minutes` | body | integer (`5`, `30`, `60`, `360`, `720`, `1440`) | — | Minutes between two checks (1440 = daily). Checks faster than daily need a plan or a credit pack: every 60 minutes with a pack or Starter, 30 with Pro, 5 with Business. |
| `wait` | body | boolean | — | Answer once the first check is done (up to 45 seconds). Counts as a history read (600 per hour). |

### Python example

```python
import os

import requests

API_KEY = os.environ["BRICKTRACK_API_KEY"]
HEADERS = {"Authorization": f"Bearer {API_KEY}"}

response = requests.post(
    "https://www.bricktrack.dev/api/v1/products",
    headers=HEADERS,
    json={'product': '75192', 'marketplace': 'com', 'target_price': 749.99},
    timeout=120,
)
response.raise_for_status()

data = response.json()
print(data)
```

### TypeScript example

```typescript
type TrackASetWithATargetPrice = {
  product_id?: string;
  set_number?: string;
  marketplace?: string;
  url?: string;
  title?: string;
  image?: string;
  brand?: string;
  currency?: string;
  price?: number;
  first_price?: number;
  lowest_price?: number;
  highest_price?: number;
  in_stock?: boolean;
  stock?: string;
  coupon?: string;
  seller?: string;
  best_sellers_rank?: string;
  target_price?: number;
  alert_on_drop?: boolean;
  alerts_paused?: boolean;
  interval_minutes?: number;
  status?: string;
  pause_reason?: string;
  last_error?: string;
  found_on?: string[];
  [key: string]: unknown;
};

const headers = { Authorization: `Bearer ${process.env.BRICKTRACK_API_KEY!}`, "Content-Type": "application/json" };

const response = await fetch("https://www.bricktrack.dev/api/v1/products", {
  method: "POST",
  headers,
  body: JSON.stringify({
  "product": "75192",
  "marketplace": "com",
  "target_price": 749.99
}),
});
if (!response.ok) throw new Error(`HTTP ${response.status}: ${await response.text()}`);

const data = (await response.json()) as TrackASetWithATargetPrice;
console.log(data);
```

### Output example

Example response from the API reference, abridged.

```json
{
  "product_id": "8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
  "set_number": "75192",
  "marketplace": "com",
  "url": "https://www.lego.com/en-us/search?q=75192",
  "title": "LEGO Star Wars Millennium Falcon 75192",
  "image": "https://www.lego.com/cdn/cs/set/assets/blt75192main/75192.jpg",
  "brand": "LEGO",
  "currency": "USD",
  "price": 799.99,
  "first_price": 849.99,
  "lowest_price": 764.99,
  "highest_price": 849.99,
  "in_stock": true,
  "stock": "Available now",
  "coupon": null,
  "seller": "example",
  "best_sellers_rank": null,
  "target_price": 749.99,
  "alert_on_drop": true,
  "alerts_paused": false,
  "interval_minutes": 1440,
  "status": "active",
  "pause_reason": null,
  "last_error": null,
  "found_on": []
}
```

### Response fields

| Field | Type | Description |
|---|---|---|
| `product_id` | string | Id of this watchlist entry |
| `set_number` | string | LEGO's set number (4 to 7 digits, printed on the box and in the set's name) |
| `marketplace` | string | LEGO store |
| `url` | string | Product page on LEGO |
| `title` | string | null until the first check |
| `image` | string | Main product image |
| `brand` | string | Brand shown by LEGO |
| `currency` | string | ISO code, e.g. USD, EUR, JPY |
| `price` | number | Latest price; null when there is no offer |
| `first_price` | number | Price at the first check. It starts over, like lowest_price and highest_price, if the price's currency changes. A price the store converted to another currency  |
| `lowest_price` | number | Lowest price seen |
| `highest_price` | number | Highest price seen |
| `in_stock` | boolean | null until the first check |
| `stock` | string | LEGO's availability text |
| `coupon` | string | Always null: LEGO pages show no coupons |
| `seller` | string | Seller of the offer shown (Buy Box) |
| `best_sellers_rank` | string | Always null: LEGO has no Best Sellers Rank |
| `target_price` | number | Alert threshold |
| `alert_on_drop` | boolean | Email when the price drops or the product is back in stock (on the free plan, for the first 5 products with an alert) |
| `alerts_paused` | boolean | true when the product has an alert set (alert_on_drop or target_price) but no email goes: past the free plan's 5 products with an alert. A plan or a credit pack |
| `interval_minutes` | integer | Minutes between two checks |
| `status` | string | Paused products aren't checked |
| `pause_reason` | string | Who paused it: user (you, resumed with paused: false) or team (our team: only we resume it, write to us; paused: false answers paused_by_team). null while activ |
| `last_error` | string | Why the last check didn't go through, if it didn't |
| `found_on` | string[] | When last_error is product_not_found: marketplaces where the set number exists |

## Change Alerts

Target price, drop alerts, check interval, or pause. Send only what changes. On the free plan, alerts (price drop, back in stock, target price) email for the first 5 products added among the active ones with an alert set; the others stay tracked, without emails (alerts_paused: true), until one of those has its alert turned off or is paused. A plan or a credit pack alerts on every product. alert_on_drop and target_price can be set on any product either way.

`PATCH https://www.bricktrack.dev/api/v1/products/{id}` · **No credit** · [API reference](https://www.bricktrack.dev/docs)

### Request parameters

| Parameter | In | Type | Required | Description |
|---|---|---|---|---|
| `id` | path | string | ✅ | product_id returned when the product was added |
| `target_price` | body | number | — | Email the owner when the price goes at or below this amount (on the free plan, for the first 5 products with an alert). null removes it. |
| `interval_minutes` | body | integer (`5`, `30`, `60`, `360`, `720`, `1440`) | — | Minutes between two checks (1440 = daily). Checks faster than daily need a plan or a credit pack: every 60 minutes with a pack or Starter, 30 with Pro, 5 with Business. |
| `alert_on_drop` | body | boolean | — | Email when the price drops or the product is back in stock (on the free plan, for the first 5 products with an alert) |
| `paused` | body | boolean | — | Stop checking (and charging) for now; false resumes, unless our team paused it (paused_by_team) |

### Python example

```python
import os

import requests

API_KEY = os.environ["BRICKTRACK_API_KEY"]
HEADERS = {"Authorization": f"Bearer {API_KEY}"}

response = requests.patch(
    "https://www.bricktrack.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
    headers=HEADERS,
    json={'target_price': 699.99, 'alert_on_drop': True},
    timeout=120,
)
response.raise_for_status()

data = response.json()
print(data)
```

### TypeScript example

```typescript
type ChangeAlerts = {
  product_id?: string;
  set_number?: string;
  marketplace?: string;
  url?: string;
  title?: string;
  image?: string;
  brand?: string;
  currency?: string;
  price?: number;
  first_price?: number;
  lowest_price?: number;
  highest_price?: number;
  in_stock?: boolean;
  stock?: string;
  coupon?: string;
  seller?: string;
  best_sellers_rank?: string;
  target_price?: number;
  alert_on_drop?: boolean;
  alerts_paused?: boolean;
  interval_minutes?: number;
  status?: string;
  pause_reason?: string;
  last_error?: string;
  found_on?: string[];
  [key: string]: unknown;
};

const headers = { Authorization: `Bearer ${process.env.BRICKTRACK_API_KEY!}`, "Content-Type": "application/json" };

const response = await fetch("https://www.bricktrack.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30", {
  method: "PATCH",
  headers,
  body: JSON.stringify({
  "target_price": 699.99,
  "alert_on_drop": true
}),
});
if (!response.ok) throw new Error(`HTTP ${response.status}: ${await response.text()}`);

const data = (await response.json()) as ChangeAlerts;
console.log(data);
```

### Output example

Example response from the API reference, abridged.

```json
{
  "product_id": "8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
  "set_number": "75192",
  "marketplace": "com",
  "url": "https://www.lego.com/en-us/search?q=75192",
  "title": "LEGO Star Wars Millennium Falcon 75192",
  "image": "https://www.lego.com/cdn/cs/set/assets/blt75192main/75192.jpg",
  "brand": "LEGO",
  "currency": "USD",
  "price": 799.99,
  "first_price": 849.99,
  "lowest_price": 764.99,
  "highest_price": 849.99,
  "in_stock": true,
  "stock": "Available now",
  "coupon": null,
  "seller": "example",
  "best_sellers_rank": null,
  "target_price": 749.99,
  "alert_on_drop": true,
  "alerts_paused": false,
  "interval_minutes": 1440,
  "status": "active",
  "pause_reason": null,
  "last_error": null,
  "found_on": []
}
```

### Response fields

| Field | Type | Description |
|---|---|---|
| `product_id` | string | Id of this watchlist entry |
| `set_number` | string | LEGO's set number (4 to 7 digits, printed on the box and in the set's name) |
| `marketplace` | string | LEGO store |
| `url` | string | Product page on LEGO |
| `title` | string | null until the first check |
| `image` | string | Main product image |
| `brand` | string | Brand shown by LEGO |
| `currency` | string | ISO code, e.g. USD, EUR, JPY |
| `price` | number | Latest price; null when there is no offer |
| `first_price` | number | Price at the first check. It starts over, like lowest_price and highest_price, if the price's currency changes. A price the store converted to another currency  |
| `lowest_price` | number | Lowest price seen |
| `highest_price` | number | Highest price seen |
| `in_stock` | boolean | null until the first check |
| `stock` | string | LEGO's availability text |
| `coupon` | string | Always null: LEGO pages show no coupons |
| `seller` | string | Seller of the offer shown (Buy Box) |
| `best_sellers_rank` | string | Always null: LEGO has no Best Sellers Rank |
| `target_price` | number | Alert threshold |
| `alert_on_drop` | boolean | Email when the price drops or the product is back in stock (on the free plan, for the first 5 products with an alert) |
| `alerts_paused` | boolean | true when the product has an alert set (alert_on_drop or target_price) but no email goes: past the free plan's 5 products with an alert. A plan or a credit pack |
| `interval_minutes` | integer | Minutes between two checks |
| `status` | string | Paused products aren't checked |
| `pause_reason` | string | Who paused it: user (you, resumed with paused: false) or team (our team: only we resume it, write to us; paused: false answers paused_by_team). null while activ |
| `last_error` | string | Why the last check didn't go through, if it didn't |
| `found_on` | string[] | When last_error is product_not_found: marketplaces where the set number exists |

## Code examples in other languages

Ready-to-run examples live in [`examples/`](examples); each reads your key from `BRICKTRACK_API_KEY`.

| Language | `create-alert` | `update-alert` |
|---|---|---|
| cURL (Bash) | [create_alert.sh](examples/curl/create_alert.sh) | [update_alert.sh](examples/curl/update_alert.sh) |
| PHP | [create_alert.php](examples/php/create_alert.php) | [update_alert.php](examples/php/update_alert.php) |
| C# | [CreateAlert.cs](examples/csharp/CreateAlert.cs) | [UpdateAlert.cs](examples/csharp/UpdateAlert.cs) |
| Go | [create_alert.go](examples/go/create_alert.go) | [update_alert.go](examples/go/update_alert.go) |
| Java | [CreateAlertExample.java](examples/java/CreateAlertExample.java) | [UpdateAlertExample.java](examples/java/UpdateAlertExample.java) |
| Ruby | [create_alert.rb](examples/ruby/create_alert.rb) | [update_alert.rb](examples/ruby/update_alert.rb) |
| Node.js | [create_alert.mjs](examples/nodejs/create_alert.mjs) | [update_alert.mjs](examples/nodejs/update_alert.mjs) |

## Use cases

- **Target prices** — Get an email once a set reaches the price you want to pay.
- **Drop alerts** — Hear about every price drop with `alert_on_drop`.
- **Restocks** — Know when a sold-out set is back in stock.

## Why BrickTrack?

- **A watchlist that runs on its own** — each LEGO set is checked on schedule, from every 5 minutes to every 24 hours depending on the plan.
- **Price history for any set number** — read every price BrickTrack has seen, free and without tracking the set.
- **Alerts by email** — price drops, target prices and sets back in stock.
- **Pay for what you check** — each price check costs 1 credit (about 30 credits a month for a set checked daily) and failed checks are refunded. Free for 50 products.
- **Use it your way** — the same API key works with the REST API, the MCP server and the Chrome extension.
- **Copy-paste examples** — Python and TypeScript in each README, 7 more languages in `examples/`.

## FAQ

### How do I authenticate?

[Create a BrickTrack account](https://www.bricktrack.dev/signup), copy your API key from [your account](https://www.bricktrack.dev/app#api) and send it as `Authorization: Bearer YOUR_API_KEY` with every request to `https://www.bricktrack.dev/api/v1`. Keys start with `brk_`.

### How much does it cost?

`POST /products`: 1 credit per price check, `PATCH /products/{id}`: No credit. BrickTrack is free for 50 products; a product checked daily uses about 30 credits a month and failed checks are refunded. See [BrickTrack pricing](https://www.bricktrack.dev/pricing).

### Who receives the alerts?

The owner of the account, by email. Each alert email costs 60 credits on the free plan, 20 with credit packs, 10 on Starter, 3 on Pro, 1 on Business; without enough credits, the alert isn't sent. On the free plan, alerts email for the first 5 products with an alert set; a plan or a credit pack alerts on every product.

### How do I remove a target price?

Send `"target_price": null` with `PATCH /products/{id}`.

### Which LEGO stores are supported?

lego.com in the US (`com`), the UK (`co.uk`), Germany (`de`) and France (`fr`), each in its own currency.

### Where do I find the set number?

It is the 4 to 7 digit number on the box and in LEGO links (`75192` for the Millennium Falcon). You can also send the whole LEGO link, or find the set number with `GET /search`.

### Which languages are supported?

Any language that can make an HTTP request. This README shows Python and TypeScript; the [`examples/`](examples) folder contains cURL, PHP, C#, Go, Java, Ruby and Node.js.

## Official SDKs

Use BrickTrack from your own language with a typed client:

| SDK | Package | Install |
| --- | --- | --- |
| Node.js | [`@bricktrack/sdk`](https://www.npmjs.com/package/@bricktrack/sdk) | `npm install @bricktrack/sdk` |
| Python | [`bricktrack`](https://pypi.org/project/bricktrack/) | `pip install bricktrack` |
| Go | [`bricktrack-go`](https://pkg.go.dev/github.com/bricktrackdev/bricktrack-go) | `go get github.com/bricktrackdev/bricktrack-go` |
| .NET | [`BrickTrack`](https://www.nuget.org/packages/BrickTrack) | `dotnet add package BrickTrack` |
| Ruby | [`bricktrack`](https://rubygems.org/gems/bricktrack) | `gem install bricktrack` |
| PHP | [`bricktrack/sdk`](https://packagist.org/packages/bricktrack/sdk) | `composer require bricktrack/sdk` |
| Java | [`bricktrack-java`](https://github.com/bricktrackdev/bricktrack-java) | build from source, see its README |
| CLI | [`@bricktrack/cli`](https://www.npmjs.com/package/@bricktrack/cli) | `npm install -g @bricktrack/cli` |
| MCP server | [`@bricktrack/mcp`](https://www.npmjs.com/package/@bricktrack/mcp) | `npx -y @bricktrack/mcp` |

## Related repositories

- [LEGO Price Tracker API](https://github.com/bricktrackdev/lego-price-tracker-api)
- [LEGO Price History API](https://github.com/bricktrackdev/lego-price-history-api)
- [LEGO Set Search API](https://github.com/bricktrackdev/lego-set-search-api)
- [All BrickTrack repositories](https://github.com/bricktrackdev)

## Support

- 📚 Read the [API reference](https://www.bricktrack.dev/docs).
- ✉️ Write to [contact@bricktrack.dev](mailto:contact@bricktrack.dev).
- 🔑 [Get your API key](https://www.bricktrack.dev/signup).

---

<p align="center">
  <a href="https://www.bricktrack.dev">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="images/logo-dark.svg">
      <img src="images/logo.svg" alt="BrickTrack" height="28">
    </picture>
  </a>
  <br>
  <sub>Built by <a href="https://www.bricktrack.dev">BrickTrack</a>. Examples are released under the MIT license.</sub>
</p>
