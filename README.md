# RunCare — Bilingual (EN/VI) Running & Health Coach App

Mobile running & health tracking application built with **Flutter**, designed for iOS (iPhone) & Android with priority integration for **Aolon Tetra 4** smartwatch (Dual-Path: Direct BLE `0x180D` + Apple HealthKit / Google Health Connect).

## Current Build Status (Sprint 2 Alpha)
- **M1 — Onboarding & Health Profile:** Bilingual EN/VI onboarding, Medical Disclaimer gate, interactive Body Profile (Weight, Height, Age, Sex, Resting HR) with real-time BMI, BMR (Mifflin-St Jeor), Tanaka HRmax, and 5 Karvonen HR Zones.
- **M2 — GPS Tracking & Aolon Tetra 4:** 2D Kalman Filter GPS smoothing, OpenStreetMap (`flutter_map`) route polyline, live Pace/Distance/Duration/Cadence, Indoor Simulator mode for instant testing, and Dual-Path Aolon Tetra 4 screen (Direct BLE `0x180D` scanner + Apple HealthKit bridge).
- **Offline-First Storage:** Local persistence for profile & run history with Post-Run Summary modal.
- **Automated iOS Build (`.ipa`):** GitHub Actions workflow `.github/workflows/ios_build.yml` runs `flutter analyze`, `flutter test`, and uploads `RunCare-iOS-Unsigned-IPA` on every push to `main`.

## Project Structure
- `docs/PRD.md` — Product Requirements Document (`T01`)
- `docs/ARCHITECTURE.md` — System & Offline-First Architecture (`T02`)
- `docs/DATABASE_SCHEMA.sql` — Supabase PostgreSQL + SQLite DDL & RLS (`T05`)
- `docs/ui_prototype/index.html` — Interactive Bilingual (EN/VI) + Dark/Light UI Prototype (`T03`)
- `docs/AOLON_TETRA4_IOS_SETUP.md` — iPhone Setup Guide for Aolon Tetra 4 (`T06`)
- `runcare_app/` — Flutter Mobile App

## Quick Test (Flutter)
```bash
cd runcare_app
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run -d chrome
```
