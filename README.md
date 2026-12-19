# Mostawa Student Mobile App (Flutter — Dart 3)

Production-ready Flutter student mobile application for **Mostawa (مستوى)** — a smart academic operations and AI early-warning platform backed by a centralized **Laravel 12 REST API**.

## Architecture
Feature-first Clean Architecture (`core/`, `features/<module>/{data,domain,presentation}`):
- **State Management**: `flutter_riverpod` (Riverpod 2.x)
- **Routing**: `go_router` with typed route constants, auth guard redirect, and `StatefulShellRoute` 5-tab bottom navigation
- **Networking**: `dio` with Bearer token interceptor, automatic 401 session handler, debug logging, and typed `ApiException` mapping
- **Repository Toggle**: Global `AppConfig.useMockApi` (`true` by default for immediate demo execution; set `--dart-define=USE_MOCK_API=false --dart-define=API_BASE_URL=https://api.mostawa.edu/api/v1` for live Laravel API)
- **Themes & Localization**: Full **Light / Dark Mode**, **English (LTR)** & **Arabic (RTL)** live switching (`Plus Jakarta Sans` + `Cairo`), and dynamic text scaling (`Small` / `Medium` / `Large`)

## Running the App
```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

### Connecting to Live Laravel 12 REST API
```bash
flutter run \
  --dart-define=USE_MOCK_API=false \
  --dart-define=API_BASE_URL=https://your-laravel-host.com/api/v1
```
