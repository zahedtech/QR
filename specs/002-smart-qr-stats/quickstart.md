# Quickstart: Smart QR + scan stats (002)

## 1. Deploy redirect page + rules

From repo root (Firebase CLI logged in):

```bash
firebase deploy --only hosting,firestore:rules
```

This publishes `public/store_redirect.html` and open **demo** rules for `scan_stats/*` (adjust before production).

## 2. Default smart URL in the app

The app prefills:

`https://qr-mall.web.app/store_redirect.html`

After Hosting deploy, this path must exist (file is `public/store_redirect.html` → URL path `/store_redirect.html`).

## 3. Verify stats

Open the smart link in mobile Safari and Chrome; Firestore document `scan_stats/global` should increment `total`, `ios`, and `android` accordingly. The **Smart QR** tab shows live counts.
