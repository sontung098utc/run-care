# RunCare — Bilingual (EN/VI) Running & Health Coach App

Mobile running & health tracking application built with **Flutter**, designed for iOS (iPhone) & Android with priority integration for **Aolon Tetra 4** smartwatch (Dual-Path: Direct BLE `0x180D` + Apple HealthKit / Google Health Connect).

## Project Structure
- `docs/PRD.md` — Product Requirements Document (`T01`)
- `docs/ARCHITECTURE.md` — System & Offline-First Architecture (`T02`)
- `docs/DATABASE_SCHEMA.sql` — Supabase PostgreSQL + SQLite DDL & RLS (`T05`)
- `docs/ui_prototype/index.html` — Interactive Bilingual (EN/VI) + Dark/Light UI Prototype (`T03`)
- `docs/AOLON_TETRA4_IOS_SETUP.md` — iPhone Setup Guide for Aolon Tetra 4 (`T06`)
- `runcare_app/` — Flutter Mobile App (Clean Architecture, i18n EN/VI, Biometrics Engine, Aolon Tetra 4 Wearable Service)

## Quick Test (Flutter)
```bash
cd runcare_app
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
```
