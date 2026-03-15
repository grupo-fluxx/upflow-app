# CI/CD Security — Upflow App

Guia para configurar pipelines CI/CD (GitHub Actions, etc.) com segurança de credenciais.

## Overview

O app Upflow usa `--dart-define-from-file` para injetar credenciais no build. O pipeline:
1. **Nunca commits credenciais** (bloqueado por `.gitignore`)
2. **Injeta credenciais em tempo de build** via ambiente do CI/CD
3. **Verifica se nenhuma credencial escapou** antes de deploy

## GitHub Actions Setup

### 1. Adicionar Secrets ao Repositório

Vá para **Settings > Secrets and variables > Actions** e adicione:

```
SUPABASE_URL_DEV
SUPABASE_ANON_KEY_DEV
SUPABASE_URL_STAGING
SUPABASE_ANON_KEY_STAGING
SUPABASE_URL_PROD
SUPABASE_ANON_KEY_PROD
SENTRY_DSN_DEV
SENTRY_DSN_PROD
POSTHOG_API_KEY
ONESIGNAL_APP_ID
REVENUECAT_IOS_PUBLIC_KEY
REVENUECAT_ANDROID_PUBLIC_KEY
```

### 2. Criar Workflow `.github/workflows/build.yml`

```yaml
name: Build & Test

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main, develop ]

jobs:
  security-check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0  # Full history para verificar todos os commits

      - name: Check for secrets in commit history
        run: |
          # Verificar se há credenciais nos commits
          git log --all --full-history -- '.dart_define/*.json' | grep -v '\.example' && {
            echo "❌ FAIL: Found .json files in commit history (should only have .example files)"
            exit 1
          }

          # Verificar se há palavras-chave suspeitas
          for pattern in "SUPABASE_ANON_KEY\|eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9\|sentry\.io\|posthog"; do
            if git log --all --oneline -p | grep -i "$pattern"; then
              echo "❌ FAIL: Found suspicious pattern: $pattern"
              exit 1
            fi
          done
          echo "✓ No secrets found in history"

  analyze:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.6.0'

      - name: Get dependencies
        run: flutter pub get

      - name: Analyze code
        run: flutter analyze

      - name: Format check
        run: dart format --line-length=100 lib --set-exit-if-changed

  build-debug:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: subosito/flutter-action@v2

      - name: Get dependencies
        run: flutter pub get

      - name: Create .dart_define for dev
        run: |
          mkdir -p .dart_define
          cat > .dart_define/dev.json << 'EOF'
          {
            "FLAVOR": "dev",
            "SUPABASE_URL": "${{ secrets.SUPABASE_URL_DEV }}",
            "SUPABASE_ANON_KEY": "${{ secrets.SUPABASE_ANON_KEY_DEV }}",
            "SENTRY_DSN": "${{ secrets.SENTRY_DSN_DEV }}",
            "POSTHOG_API_KEY": "${{ secrets.POSTHOG_API_KEY }}",
            "POSTHOG_HOST": "https://app.posthog.com",
            "ONESIGNAL_APP_ID": "${{ secrets.ONESIGNAL_APP_ID }}",
            "REVENUECAT_IOS_PUBLIC_KEY": "${{ secrets.REVENUECAT_IOS_PUBLIC_KEY }}",
            "REVENUECAT_ANDROID_PUBLIC_KEY": "${{ secrets.REVENUECAT_ANDROID_PUBLIC_KEY }}"
          }
          EOF

      - name: Build APK (debug)
        run: flutter build apk --flavor dev --dart-define-from-file=.dart_define/dev.json --debug

      - name: Upload APK
        uses: actions/upload-artifact@v3
        with:
          name: app-debug.apk
          path: build/app/outputs/apk/dev/debug/

  build-prod:
    if: github.ref == 'refs/heads/main' && github.event_name == 'push'
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: subosito/flutter-action@v2

      - name: Get dependencies
        run: flutter pub get

      - name: Create .dart_define for prod
        run: |
          mkdir -p .dart_define
          cat > .dart_define/prod.json << 'EOF'
          {
            "FLAVOR": "prod",
            "SUPABASE_URL": "${{ secrets.SUPABASE_URL_PROD }}",
            "SUPABASE_ANON_KEY": "${{ secrets.SUPABASE_ANON_KEY_PROD }}",
            "SENTRY_DSN": "${{ secrets.SENTRY_DSN_PROD }}",
            "POSTHOG_API_KEY": "${{ secrets.POSTHOG_API_KEY }}",
            "POSTHOG_HOST": "https://app.posthog.com",
            "ONESIGNAL_APP_ID": "${{ secrets.ONESIGNAL_APP_ID }}",
            "REVENUECAT_IOS_PUBLIC_KEY": "${{ secrets.REVENUECAT_IOS_PUBLIC_KEY }}",
            "REVENUECAT_ANDROID_PUBLIC_KEY": "${{ secrets.REVENUECAT_ANDROID_PUBLIC_KEY }}"
          }
          EOF

      - name: Build APK (release)
        run: flutter build apk --flavor prod --dart-define-from-file=.dart_define/prod.json --release

      - name: Build App Bundle
        run: flutter build appbundle --flavor prod --dart-define-from-file=.dart_define/prod.json --release

      - name: Upload artifacts
        uses: actions/upload-artifact@v3
        with:
          name: app-release
          path: build/app/outputs/

      # Opcional: Deploy para Play Store, TestFlight, etc.
      # - name: Deploy to Play Store
      #   uses: r0adkll/upload-google-play@v1
      #   with:
      #     serviceAccountJsonPlainText: ${{ secrets.PLAY_STORE_KEY }}
      #     packageName: com.upflow.app
      #     releaseFiles: 'build/app/outputs/bundle/prodRelease/*.aab'
      #     track: internal
```

### 3. GitHub Actions — Proteções Adicionais

Adicione branch protection rules em **Settings > Branches > Add rule**:

```
Branch name pattern: main

Require a pull request before merging:
  ✓ Required approvals: 1
  ✓ Dismiss stale reviews
  ✓ Require status checks to pass: build-debug, analyze
  ✓ Require branches to be up to date
  ✓ Require code review from code owners (optional)
```

## Manual Pre-Deployment Checks

Antes de fazer deploy manual, execute:

```bash
#!/bin/bash
# scripts/pre-deploy.sh

set -e

echo "🔐 Pre-Deployment Security Checks"

# 1. Verificar que não há credenciais na última mudança
echo "→ Checking last commits..."
if git log --oneline -5 -p | grep -i "api_key\|secret\|password\|supabase_url"; then
  echo "❌ ABORT: Found credentials in recent commits"
  exit 1
fi

# 2. Verificar análise
echo "→ Running analysis..."
flutter analyze || {
  echo "❌ ABORT: Analysis failed"
  exit 1
}

# 3. Verificar .dart_define
if [[ ! -f ".dart_define/prod.json" ]]; then
  echo "❌ ABORT: .dart_define/prod.json not found"
  exit 1
fi

# 4. Validar que prod.json não está versionado
if git check-ignore .dart_define/prod.json | grep -q .; then
  echo "✓ .dart_define/prod.json is properly git-ignored"
else
  echo "❌ ABORT: .dart_define/prod.json is NOT git-ignored"
  exit 1
fi

echo ""
echo "✅ All security checks passed!"
echo ""
echo "Ready for deployment. Next steps:"
echo "  1. flutter build appbundle --flavor prod --dart-define-from-file=.dart_define/prod.json --release"
echo "  2. Upload to Play Store / TestFlight"
```

Salve como `scripts/pre-deploy.sh` e execute:
```bash
chmod +x scripts/pre-deploy.sh
./scripts/pre-deploy.sh
```

## Environment-Specific Configurations

### Development (CI)
```json
{
  "FLAVOR": "dev",
  "SUPABASE_URL": "https://dev.supabase.co",
  "SUPABASE_ANON_KEY": "dev-anon-key",
  "SENTRY_DSN": "https://dev@sentry.io/project",
  "POSTHOG_API_KEY": "dev-posthog-key",
  ...
}
```

### Staging (CI/CD)
```json
{
  "FLAVOR": "staging",
  "SUPABASE_URL": "https://staging.supabase.co",
  "SUPABASE_ANON_KEY": "staging-anon-key",
  "SENTRY_DSN": "https://staging@sentry.io/project",
  ...
}
```

### Production (Manual or CD)
```json
{
  "FLAVOR": "prod",
  "SUPABASE_URL": "https://prod.supabase.co",
  "SUPABASE_ANON_KEY": "prod-anon-key",
  "SENTRY_DSN": "https://prod@sentry.io/project",
  ...
}
```

## Secrets Rotation

Rodie credenciais regularmente:

```bash
#!/bin/bash
# scripts/rotate-secrets.sh
# Execute quarterly

echo "🔄 Rotating credentials..."
echo ""
echo "1. Supabase:"
echo "   - Go to supabase.com > Settings > API"
echo "   - Regenerate anon key"
echo "   - Update GitHub Secrets: SUPABASE_ANON_KEY_PROD"
echo ""
echo "2. Sentry:"
echo "   - Go to sentry.io > Settings > Projects"
echo "   - Generate new DSN"
echo "   - Update GitHub Secrets: SENTRY_DSN_PROD"
echo ""
echo "3. PostHog:"
echo "   - Go to posthog.com > Settings > API Keys"
echo "   - Create new key, deprecate old"
echo "   - Update GitHub Secrets: POSTHOG_API_KEY"
echo ""
echo "4. OneSignal, RevenueCat, etc.:"
echo "   - Repeat same pattern per service"
echo ""
echo "After rotation:"
echo "  - Update .dart_define/dev.json.example with new keys"
echo "  - Commit example file"
echo "  - Notify team"
```

## Disaster Recovery

Se credenciais foram acidentalmente expostas:

1. **Immediate:**
   - [ ] Rotate ALL credentials (Supabase, Sentry, PostHog, OneSignal, etc.)
   - [ ] Update GitHub Secrets
   - [ ] Delete workflow artifacts contendo credenciais

2. **Short-term (same day):**
   - [ ] Review git log para verificar onde foram expostas
   - [ ] Se em branches locais: delete branch
   - [ ] Se em main: usar `git filter-repo` para remover histórico

3. **Long-term:**
   - [ ] Audit aplicação logs para abusos
   - [ ] Implementar rate limiting
   - [ ] Adicionar alertas em Sentry/PostHog para atividade anormal

## References

- [GitHub Actions Secrets](https://docs.github.com/en/actions/security-guides/encrypted-secrets)
- [OWASP CI/CD Security](https://cheatsheetseries.owasp.org/cheatsheets/CI_CD_Security_Cheat_Sheet.html)
- [Flutter Security Best Practices](https://flutter.dev/docs/deployment/security)
- [Supabase Security](https://supabase.com/docs/guides/security/security-overview)

---

**Questions?** Contact your DevOps/Security team.
