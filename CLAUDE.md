# Upflow App — Development Guide

## Quick Start

### Run the App

```bash
# Option 1: Using Makefile (recommended)
make dev-chrome          # Run on Chrome
make dev-web            # Run on web
make dev-android        # Run on Android
make dev-ios            # Run on iOS

# Option 2: Using script
./scripts/dev.sh         # Run on Chrome (default)
./scripts/dev.sh web     # Run on web
./scripts/dev.sh android # Run on Android
./scripts/dev.sh ios     # Run on iOS

# Option 3: Direct Flutter command (with env vars)
flutter run -d chrome --dart-define-from-file=.dart_define/dev.json
```

### Quality & Testing

```bash
make run-lint            # Run linter
make run-tests           # Run tests
make run-analyze         # Code analysis
```

### Build for Production

```bash
make build-web           # Build web
make build-apk           # Build Android APK
make build-ios           # Build iOS IPA
```

### Maintenance

```bash
make setup               # Get packages & setup
make clean               # Clean build artifacts
make help                # Show all commands
```

## Development Environment

### Stack
- **Framework:** Flutter 3.41.4
- **Backend:** Supabase + PostgreSQL
- **State Management:** Riverpod
- **Routing:** GoRouter
- **Auth:** Supabase Auth with RLS policies
- **Analytics:** Sentry + PostHog
- **Notifications:** OneSignal

### Configuration

Environment variables are managed via `.dart_define/` files:
- `dev.json` — Development environment
- `staging.json` — Staging environment (example)
- `prod.json` — Production environment (example)

**Never commit actual credentials.** Use the example files as templates.

### Key Features
- Meditation & sleep tracking
- Mood tracking (1-5 scale after each session)
- Secure token storage with dependency injection
- RLS policies for data isolation
- Connection pooling enabled in Supabase

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── app/                      # App configuration
├── supabase/                 # Supabase config & services
├── core/                     # Core services (auth, config)
├── nav.dart                  # GoRouter setup
├── features/                 # Feature modules (auth, home, etc.)
└── theme/                    # Design system

.dart_define/
├── dev.json                  # Dev environment vars (git-ignored)
├── staging.json.example      # Staging template
└── prod.json.example         # Production template

scripts/
└── dev.sh                    # Development helper script

Makefile                      # Development automation
```

## Troubleshooting

### Supabase Error on `flutter run`

**Problem:** "SUPABASE_URL and SUPABASE_ANON_KEY are not configured"

**Solution:** Always use the Makefile or script:
```bash
make dev-chrome              # ✅ Correct
./scripts/dev.sh             # ✅ Correct
flutter run -d chrome        # ❌ Missing env vars
```

### Hot Reload Not Working

1. Check Flutter DevTools console for errors
2. Try hot restart: press `R` in terminal
3. Run `make clean && make setup`

### Build Issues

```bash
make clean                   # Clear build artifacts
flutter pub get              # Update dependencies
make run-lint               # Check for errors
```

## Useful Links

- [Supabase Docs](https://supabase.com/docs)
- [Flutter Docs](https://flutter.dev/docs)
- [Riverpod Docs](https://riverpod.dev)
- [GoRouter Docs](https://pub.dev/packages/go_router)

---

*Last updated: 2026-03-15*
*Framework: Flutter 3.41.4 | Dart 3.11.1*
