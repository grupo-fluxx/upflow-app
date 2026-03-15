# Security Configuration — Upflow App

## Overview

All secrets and API keys are managed via **Flutter `--dart-define-from-file`** with JSON configuration files per flavor (dev, staging, prod). No credentials are stored in code.

## Setup Instructions

### 1. Create `.dart_define/` Configuration Files

The `.dart_define/` directory contains flavor-specific configuration:

- **`.dart_define/dev.json.example`** — Template for dev environment (versionned, safe to share)
- **`.dart_define/dev.json`** — Actual dev secrets (git-ignored, never commit)
- **`.dart_define/staging.json.example`** — Template for staging (versionned)
- **`.dart_define/staging.json`** — Actual staging secrets (git-ignored)
- **`.dart_define/prod.json.example`** — Template for production (versionned)
- **`.dart_define/prod.json`** — Actual production secrets (git-ignored)

### 2. Configure Your Development Environment

```bash
# Copy the example file
cp .dart_define/dev.json.example .dart_define/dev.json

# Edit with your dev Supabase credentials and API keys
nano .dart_define/dev.json
```

**Required fields** for dev environment:
```json
{
  "FLAVOR": "dev",
  "SUPABASE_URL": "https://YOUR_PROJECT.supabase.co",
  "SUPABASE_ANON_KEY": "eyJ...",
  "SENTRY_DSN": "",
  "POSTHOG_API_KEY": "",
  "POSTHOG_HOST": "https://app.posthog.com",
  "ONESIGNAL_APP_ID": "",
  "REVENUECAT_IOS_PUBLIC_KEY": "",
  "REVENUECAT_ANDROID_PUBLIC_KEY": ""
}
```

### 3. Run the App

Use the provided Makefile targets:

```bash
# Development
make run-dev

# Staging (requires .dart_define/staging.json)
make run-staging

# Production (requires .dart_define/prod.json)
make run-prod
```

Or manually:

```bash
flutter run --flavor dev --dart-define-from-file=.dart_define/dev.json
```

## Obtaining API Keys

### Supabase
1. Go to [Supabase Dashboard](https://app.supabase.com)
2. Select your project
3. Settings > API > Copy **Project URL** → `SUPABASE_URL`
4. Settings > API > Copy **anon public key** → `SUPABASE_ANON_KEY`

### Sentry
1. Create a Sentry project at [sentry.io](https://sentry.io)
2. Go to Settings > Projects > Select your project
3. Copy the **DSN** (Data Source Name) → `SENTRY_DSN`
4. Leave empty for development

### PostHog
1. Sign up at [posthog.com](https://posthog.com)
2. Go to Settings > Projects
3. Copy **Project API Key** → `POSTHOG_API_KEY`
4. Leave empty for development

### OneSignal
1. Create an app at [onesignal.com](https://onesignal.com)
2. Go to Settings > Keys & IDs
3. Copy **App ID** → `ONESIGNAL_APP_ID`

### RevenueCat
1. Sign up at [revenuecat.com](https://revenuecat.com)
2. Go to Project Settings > API Keys
3. Copy **iOS Public Key** → `REVENUECAT_IOS_PUBLIC_KEY`
4. Copy **Android Public Key** → `REVENUECAT_ANDROID_PUBLIC_KEY`

## Security Best Practices

### ✅ DO
- **Keep `.json` files local.** Never commit real credentials.
- **Use `.example` files as documentation.** Share these with the team.
- **Use different credentials per environment.** Dev ≠ Staging ≠ Prod.
- **Rotate API keys regularly**, especially for production.
- **Use read-only keys where possible** (e.g., Supabase anon key has RLS).

### ❌ DON'T
- **Never commit `.dart_define/*.json` files** (unless they're `.example`).
- **Never hardcode credentials in Dart code.**
- **Never share `.json` files** with credentials in Slack, email, or chat.
- **Never use production credentials in development.**
- **Never commit `android/local.properties`** or `ios/Flutter/Generated.xcconfig`.

## Git Safety

The `.gitignore` file is configured to prevent accidental commits:

```gitignore
# Flutter dart-define secrets (keep .example files for documentation)
.dart_define/*.json
!.dart_define/*.example.json
```

Verify your `.json` files are ignored:
```bash
git status
# Should NOT show .dart_define/dev.json, staging.json, or prod.json
```

## CI/CD Integration

For CI/CD pipelines (GitHub Actions, CircleCI, etc.):

1. **Store secrets in CI/CD environment variables** (GitHub Secrets, etc.)
2. **Generate `.dart_define/` files during build:**

```bash
# Example for GitHub Actions
cat > .dart_define/prod.json << EOF
{
  "FLAVOR": "prod",
  "SUPABASE_URL": "${{ secrets.SUPABASE_URL }}",
  "SUPABASE_ANON_KEY": "${{ secrets.SUPABASE_ANON_KEY }}",
  ...
}
EOF

flutter build apk --flavor prod --dart-define-from-file=.dart_define/prod.json
```

## Troubleshooting

### "SUPABASE_URL and SUPABASE_ANON_KEY are not configured"

**Solution:** Ensure you're running with the correct flag:
```bash
flutter run --flavor dev --dart-define-from-file=.dart_define/dev.json
# Or use make run-dev
```

### "Error: Cannot open file `.dart_define/dev.json`"

**Solution:** Create the file from the example:
```bash
cp .dart_define/dev.json.example .dart_define/dev.json
nano .dart_define/dev.json  # Edit with your actual credentials
```

### API key shows as empty in app

**Solution:** Verify the `.dart_define/*.json` file has the correct key-value pairs and is being passed correctly to Flutter.

```bash
flutter run -v --flavor dev --dart-define-from-file=.dart_define/dev.json 2>&1 | grep -i "dart-define"
```

## References

- [Flutter documentation on --dart-define](https://flutter.dev/docs/release/breaking-changes/dart-define-to-environment)
- [Supabase Security Best Practices](https://supabase.com/docs/guides/getting-started/best-practices)
- [12 Factor App — Config](https://12factor.net/config)
