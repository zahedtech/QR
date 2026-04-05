# Implementation Plan: Smart QR Page (002-smart-qr-stats)

**Branch**: `002-smart-qr-stats` | **Date**: 2026-04-05 | **Spec**: [spec.md](./spec.md)

## Summary

Flutter: dark RTL-friendly **Smart QR** screen with Apple/Play URL fields, **redirect base URL**, **generate** action, **flow diagram**, single **QR** with caption, **download** (PNG to gallery) and **share** (image + link). **Scan statistics** (total / iOS / Android) from Firestore `scan_stats/global`. Static **`public/store_redirect.html`** for Firebase Hosting: redirects by UA and increments counters via Firestore (demo rules).

## Technical Context

- **Stack**: Flutter 3.x, Firebase (existing project `qr-mall`), Firestore, Hosting optional deploy.
- **New deps**: `share_plus`, `path_provider`, `gal` (save to gallery), `permission_handler` (Android 13+).
- **Files**: `lib/screens/smart_qr_screen.dart`, `lib/services/smart_store_url_builder.dart`, `lib/services/scan_stats_service.dart`, `public/store_redirect.html`.

## Constitution

Placeholder constitution — no extra gates.
