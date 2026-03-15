# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Upflow** is a meditation, sleep, and mindfulness app built with Flutter. The core differentiator is a proprietary 3-pillar method:
- **Mind (Mente):** Guided meditations focused on anxiety reduction and emotional regulation
- **Sleep (Sono):** Sleep stories, ambient sounds, and wind-down routines
- **Day (Dia):** Micro-practices (30-90 seconds) triggered via notifications for real-time interventions

Key innovation: mood tracking (mood_after: 1-5 scale) on every session, with adaptive recommendations based on mood_delta trends.

## Development Rules

### ⛔ NEVER
- Implement without showing options first (always 1, 2, 3 format)
- Delete/remove content without asking first
- Delete anything created in the last 7 days without explicit approval
- Change something that was already working
- Pretend work is done when it isn't
- Process batch without validating one first
- Add features that weren't requested
- Use mock data when real data exists in database
- Explain/justify when receiving criticism (just fix)
- Trust AI/subagent output without verification
- Create from scratch when similar exists in squads/

### ✅ ALWAYS
- Present options as "1. X, 2. Y, 3. Z" format
- Use `AskUserQuestion` tool for clarifications
- Check `squads/` and existing components before creating new
- Read COMPLETE schema before proposing database changes
- Investigate root cause when error persists
- Commit before moving to next task
- Create handoff in `docs/sessions/YYYY-MM/` at end of session

## Tech Stack

| Layer | Technology |
|-------|-----------|
| **Frontend** | Flutter (Dart 3.6+) with Material Design 3 |
| **State Mgmt** | Riverpod (reactive providers, family modifiers) |
| **Routing** | GoRouter (declarative navigation, deep-linking support) |
| **Backend** | Supabase (PostgreSQL + Auth + RLS) |
| **Audio** | just_audio + audio_service (background playback) |
| **Monetization** | RevenueCat (IAP) + Hotmart (external sales) |
| **Analytics** | PostHog (event tracking) + Sentry (error monitoring) |
| **Notifications** | OneSignal (push + contextual micro-practice prompts) |
| **Localization** | Flutter i18n (.arb files): pt-BR, en, es |
| **Local Storage** | Hive (key-value, for offline cache) |
| **Persistence** | Hive + Supabase session cache |

## Directory Structure

```
lib/
├── main.dart                           # App entry, Sentry init, flavor detection
├── app/
│   └── app.dart                        # Root ConsumerStatefulWidget, router config
├── core/
│   ├── config/                         # AppConfig, flavor enum
│   ├── auth/                           # SupabaseAuthListenable, auth cache
│   ├── routing/                        # AppRoutes (route paths, GoRouter setup)
│   ├── notifications/                  # OneSignalService, notifications providers
│   ├── analytics/                      # PostHog service, analytics events, route observer
│   └── l10n/                           # i18n delegates, app strings
├── features/                           # Feature modules (feature-per-folder)
│   ├── auth/                           # Login/signup/reset password
│   ├── onboarding/                     # 8-screen questionnaire → plan generation
│   ├── home/                           # Home tab, plan progress, quick sessions
│   ├── sleep/                          # Sleep stories, ambient sounds, sleep logs
│   ├── mind/                           # Meditation catalog, categories, search
│   ├── programs/                       # Program catalog, details, progress tracking
│   ├── profile/                        # User stats, streaks, mood graphs, account settings
│   ├── paywall/                        # Subscription/IAP entry point
│   ├── player/                         # Audio player UI, mini-player, mood check-in
│   ├── session/                        # Session details screen (session/:id route)
│   └── shell/                          # Bottom navigation shell layout
├── supabase/
│   ├── supabase_config.dart           # SupabaseClient init, env vars
│   ├── migrations/                     # SQL migration files
│   └── seed.sql                        # Initial data seeding
├── nav.dart                            # AppRouter definition, auth redirect logic
├── theme.dart                          # ThemeData, colors (#00879A primary), gradients
└── l10n/                               # Generated i18n files

features/ PATTERN:
  {feature}/
    ├── data/
    │   ├── {feature}_repository.dart    # Supabase calls, error handling
    │   └── {feature}_providers.dart     # Riverpod FutureProvider/StateProvider
    ├── presentation/
    │   ├── {feature}_page.dart          # Top-level ConsumerWidget or ConsumerStatefulWidget
    │   ├── components/                  # Reusable UI parts
    │   └── providers/                   # UI state (local to feature)
    └── domain/ (optional)               # Business logic, DTOs
```

## Common Commands

### Development
```bash
# Install dependencies
flutter pub get

# Run dev flavor (uses dev Supabase project, test API keys)
flutter run --flavor dev

# Run with specific device/emulator
flutter run -d <device-id>

# Watch mode (hot reload on file changes)
flutter run --flavor dev
```

### Code Quality
```bash
# Lint analysis
flutter analyze

# Format code (all Dart files)
dart format .

# Check for formatting issues
dart format --line-length=100 lib --set-exit-if-changed

# Fix imports (organize and remove unused)
dart fix --apply
```

### Testing
```bash
# Run all tests
flutter test

# Run single test file
flutter test test/features/auth/auth_controller_test.dart

# Run with coverage
flutter test --coverage
```

### Building
```bash
# Build APK (Android)
flutter build apk --flavor prod

# Build iOS app
flutter build ios --flavor prod

# Build web
flutter build web --flavor prod
```

### Database & Migrations
```bash
# Apply pending Supabase migrations (if CLI installed)
supabase migration up

# View migration status
supabase migration list
```

## Architecture Patterns

### Riverpod Providers

Use immutable, async-first provider definitions:

```dart
// Data layer
final userSessionProvider = FutureProvider.autoDispose<Session?>((ref) async {
  return await SupabaseConfig.auth.currentSession;
});

// Repository as provider
final homeRepositoryProvider = Provider((ref) => HomeRepository(ref.watch(supabaseProvider)));

// StateProvider for UI-only state (toggles, form fields)
final isLoadingProvider = StateProvider((ref) => false);

// FamilyProvider for parameterized queries
final sessionDetailsProvider = FutureProvider.family<Session?, String>((ref, sessionId) async {
  return await ref.read(homeRepositoryProvider).getSessionById(sessionId);
});
```

**Key points:**
- Use `autoDispose` on expensive providers (queries, subscriptions)
- Repositories return raw data; providers handle Supabase client injection
- Never put BuildContext in providers — only in widgets

### Feature Structure

Each feature is self-contained with clear data/presentation boundary:

1. **data/repository.dart** — Supabase queries, error handling
2. **data/providers.dart** — Riverpod FutureProvider wrappers
3. **presentation/pages** — Consumer widgets that read providers
4. **presentation/components** — Reusable UI (buttons, cards, forms)

Example flow:
```dart
// In presentation page
final homeData = ref.watch(homeRepositoryProvider.getHomeData());

homeData.when(
  data: (data) => HomeContent(data: data),
  loading: () => const ShimmerLoader(),
  error: (err, st) => ErrorWidget(error: err),
);
```

### Authentication & Route Protection

GoRouter `redirect` intercepts unauthorized access:

```dart
// nav.dart
redirect: (context, state) async {
  final user = SupabaseConfig.auth.currentSession?.user;

  if (user == null && !state.location.startsWith('/onboarding')) {
    return '/onboarding/welcome';
  }
  return null; // Allow navigation
}
```

On auth change, `SupabaseAuthListenable` triggers router refresh → redirects users as needed.

### Audio Playback & Mood Check-in

Session player pattern:

1. **Audio playback** via `just_audio` (managed by `audio_service` for background)
2. **On completion** → mood check-in dialog (or post-session screen)
3. **session_logs entry** created with `mood_after` value
4. **Streak calculation** updates if session was on plan

The mood_after value drives:
- Trend analysis (which meditation types improve mood most)
- Adaptive recommendations in profile
- Retention metrics in analytics

## Key Features Architecture

### Onboarding (Features > 8 screens)
- Screen 1: Welcome (brand intro)
- Screen 2: Goal (primary_goal: relieve_anxiety, better_sleep, focus)
- Screen 3: Life Context (work_stress, parenting, student, etc.)
- Screen 4: Meditation Experience (never, tried_once, regular)
- Screen 5: Preferred Time (morning, afternoon, evening, flexible)
- Screen 6: Session Duration (5, 10, 15, 20 minutes)
- Screen 7: Notification Timing (when to receive micro-practice prompts)
- Screen 8: Review + Create 21-day Plan

→ Calls RPC `generate_onboarding_plan()` (Supabase Edge Function) → inserts `user_plans` record

### Session Player
- Displays session metadata (narrator, duration, category, thumbnail)
- Plays audio; logs progress_seconds
- On completion or user skip → mood_after dialog
- Creates `session_logs` entry with source (plan | catalog | quick | program | micro)

### Mood Tracking (Data Differentiator)
- `mood_after: 1–5` collected after every session
- Aggregated by session category and program
- Dashboard shows "Sessions that improved your mood most" (mood_delta analysis)
- Drives adaptive recommendations: "Your breathing exercises work 40% better for you than body scans"

### Programs (21-day + Advanced Tracks)
- `21-day` programs come with all users (onboarding plan)
- "Advanced Tracks" are:
  - **Subscription-gated** (access_type: subscription)
  - **One-time purchase** (access_type: paid, price, hotmart_product_id)
- Each program has ordered sessions (`program_sessions` junction table)
- User progress tracked in `user_programs` (current_day, status)

### Streaks
- `streaks` table tracks: current_streak, longest_streak, last_session_date
- Updated whenever `session_logs` is created AND the session's `started_at` date is today
- Used in home page hero card and profile badges

## Environment & Configuration

### Flavors (dev/staging/prod)

Flavors are Flutter build variants with different Supabase projects and secrets:

```bash
flutter run --flavor dev      # Uses dev Supabase (testing)
flutter run --flavor staging  # Uses staging Supabase
flutter run --flavor prod     # Uses production Supabase
```

Managed via:
- `lib/core/config/app_config.dart` — reads `String.fromEnvironment('FLAVOR')`
- `lib/core/config/app_flavor.dart` — enum + flavor-specific constants
- `.env` / `.env.example` — keys loaded during build

### Supabase Initialization

`lib/supabase/supabase_config.dart`:
```dart
Future<void> SupabaseConfig.initialize() async {
  await Supabase.initialize(
    url: 'https://<project>.supabase.co',
    anonKey: 'eyJhbGc...',
  );
}
```

Called in `main()` before runApp. If initialization fails, app warns but continues (user prompted to retry on first action).

## Localization (i18n)

- **System:** Flutter's `AppLocalizations` + `.arb` files
- **Supported locales:** pt-BR, en, es (in `lib/l10n/`)
- **Access:** `AppStrings.of(context).appTitle` (type-safe generated getters)
- **Generation:** `flutter gen-l10n` — generates `lib/l10n/app_localizations*.dart`

When adding new strings:
1. Edit `lib/l10n/app_pt.arb` (Portuguese source)
2. Add entries to `app_en.arb` and `app_es.arb`
3. Run `flutter gen-l10n`
4. Access via `AppStrings.of(context).{yourKey}`

## Error Handling & Monitoring

### Sentry Integration
Initialized in `main.dart` if `SENTRY_DSN` is provided:
```dart
const dsn = String.fromEnvironment('SENTRY_DSN', defaultValue: '');
if (dsn.isNotEmpty) {
  await SentryFlutter.init(...);
}
```

Use for:
- Uncaught exceptions
- Flutter framework errors
- Custom breadcrumbs: `Sentry.captureMessage('User clicked submit')`

### PostHog Analytics
Initialized in `UpflowApp.initState()`:
```dart
final analytics = ref.read(analyticsServiceProvider);
await analytics.initialize(supabaseAuth: SupabaseConfig.auth);
```

Events tracked:
- Screen views (via `AnalyticsRouteObserver`)
- Button taps
- Session completions (with mood_after)
- Subscription purchases
- Onboarding progress

## Theme & Design System

Primary color: **#00879A** (teal) — used in:
- Active icons, buttons, progress bars
- Focus states, selected tabs
- Badge backgrounds

Gradients:
- **Sleep:** dark blue → teal
- **Meditation:** deep purple → primary teal
- **Ambient Sounds:** slate-blue → primary teal

Implemented in `lib/theme.dart` as `lightTheme` and `darkTheme` (respects system preference).

## Data Validation & Type Safety

- Use **sealed classes** / **unions** for variant data (e.g., `Result<T>` for async operations)
- **Code generation** for JSON (use `freezed` or `json_serializable` if needed for DTOs)
- **Dart Analyzer** catches type mismatches — always run before commits

## Performance Considerations

1. **Audio playback:** `audio_service` handles background playback — session doesn't pause when app loses focus
2. **Database queries:** Use `select().limit(10)` to avoid loading all rows
3. **Provider subscriptions:** Mark expensive providers with `.autoDispose`
4. **Image caching:** Flutter caches images by default; clear via `ImageCache.clear()` if needed
5. **Hive** for offline cache — reduces Supabase hits on repeat navigation

## Git & Commits

Follow conventional commits (enforced by AIOS framework in `.claude/CLAUDE.md`):
```bash
git add lib/features/home/presentation/home_page.dart
git commit -m "feat: add mood trend graph to home page [Story X.Y]"
```

## Testing Strategy

- **Unit tests** for repositories and business logic
- **Widget tests** for UI components (especially forms, dialogs)
- **Integration tests** for critical flows (auth, onboarding, session completion)
- Run `flutter test` before pushing

## Common Debugging

### Hot Reload Not Working
```bash
flutter run --no-fast-start
```

### Clear Cache
```bash
flutter clean
flutter pub get
```

### Check Dart Analysis
```bash
flutter analyze
```

### Verbose Logging
```bash
flutter run -v
```

---

## Quick Reference Links

- **Flutter Docs:** https://docs.flutter.dev
- **Riverpod Guide:** https://riverpod.dev
- **GoRouter Docs:** https://pub.dev/packages/go_router
- **Supabase Docs:** https://supabase.com/docs
- **Project PRD:** See `PRD.md` for product roadmap (phases 0–12, with acceptance criteria)
