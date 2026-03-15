# Security Checklist — Before Commit/Push

Checklist de segurança para garantir que nenhuma credencial é acidentalmente commitada.

## ✓ Pre-Commit Checklist

Antes de fazer `git commit`:

- [ ] **Não modifiquei `.dart_define/dev.json`** (arquivo local, nunca commitar)
- [ ] **Não há `SUPABASE_URL` ou `SUPABASE_ANON_KEY` no código**
  ```bash
  grep -r "htdhpvomjejvjhoiqorz\|eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9" lib/
  # Deve retornar vazio
  ```

- [ ] **Não há hardcoded de outras credenciais**
  ```bash
  grep -r "sentry\|posthog\|onesignal\|revenuecat" lib/ | grep -v "String.fromEnvironment"
  # Deve retornar vazio ou apenas imports
  ```

- [ ] **Não commitei arquivos `.env`, `.env.local`, ou `.key`**
  ```bash
  git status | grep -E "\.env|\.key|\.pem"
  # Não deve mostrar nada
  ```

- [ ] **`.gitignore` está bloqueando os arquivos secretos**
  ```bash
  git check-ignore .dart_define/dev.json
  # Deve retornar ".dart_define/dev.json" (arquivo ignorado)
  ```

## ✓ Pre-Push Checklist

Antes de fazer `git push`:

- [ ] **Análise Dart passou sem críticos**
  ```bash
  flutter analyze
  # Sem erros "error:" ou "SEVERE"
  ```

- [ ] **Código está formatado**
  ```bash
  dart format .
  git diff  # Não deve haver mudanças grandes
  ```

- [ ] **Nenhuma credencial nos commits**
  ```bash
  git log --oneline -5 | while read commit; do
    git show $commit | grep -i "api_key\|secret\|password" && echo "FOUND CREDENTIAL IN $commit"
  done
  # Não deve retornar nada
  ```

- [ ] **`.dart_define/` não está sendo commitado** (exceto `.example`)
  ```bash
  git status | grep ".dart_define/"
  # Só deve mostrar .dart_define/*.example.json se novo
  ```

## ✓ Security Scanning (Recomendado)

Para maior confiança, execute:

### 1. Verificar secrets com `detect-secrets` (Python)
```bash
pip install detect-secrets

# Scan the repo
detect-secrets scan lib/ --baseline .secrets.baseline

# Verificar se encontrou algo suspeito
detect-secrets audit .secrets.baseline
```

### 2. Verificar antes de push com git hook
Crie `.git/hooks/pre-push` (não versionado):
```bash
#!/bin/bash
# Bloqueia push com credenciais suspeitas
set -e

echo "Checking for credentials in commits..."

# Check all commits to be pushed
git diff --name-only origin/main...HEAD | while read file; do
  if [[ $file == *.dart ]]; then
    git show HEAD:$file | grep -i "api_key\|secret\|password\|token" && {
      echo "❌ BLOCKED: Found potential credential in $file"
      exit 1
    }
  fi
done

echo "✓ Security check passed"
```

Permita execução:
```bash
chmod +x .git/hooks/pre-push
```

## ✓ Common Mistakes to Avoid

### ❌ Não faça:
```dart
// BAD: Hardcoded credential
class SupabaseConfig {
  static const String url = 'https://xxx.supabase.co';
  static const String key = 'eyJ...';
}

// BAD: Committed .env file
SUPABASE_URL="https://xxx.supabase.co"
SUPABASE_KEY="eyJ..."
```

### ✅ Faça:
```dart
// GOOD: From environment
class SupabaseConfig {
  static const String _url = String.fromEnvironment('SUPABASE_URL');
  static const String _key = String.fromEnvironment('SUPABASE_ANON_KEY');

  static Future<void> initialize() async {
    if (_url.isEmpty || _key.isEmpty) {
      throw Exception('Credentials not configured');
    }
    // ...
  }
}

// GOOD: Local .json file (git-ignored)
.dart_define/
  ├── dev.json (never commit)
  ├── dev.json.example (commit this)
  ├── prod.json (never commit)
  └── prod.json.example (commit this)
```

## ✓ If You Accidentally Committed Credentials

**If you pushed credentials to GitHub:**

1. **Immediately rotate all credentials:**
   - Supabase: Generate new anon key
   - Sentry: Create new DSN
   - PostHog: New API key
   - OneSignal: New App ID
   - etc.

2. **Remove from Git history** (nuclear option):
   ```bash
   # Install git-filter-repo (recommended over git filter-branch)
   pip install git-filter-repo

   # Remove the file from all commits
   git filter-repo --path .dart_define/dev.json --invert-paths
   ```

3. **Force push to delete** (dangerous, use sparingly):
   ```bash
   git push origin main --force-with-lease
   ```

4. **Force update on all branches/PRs** if needed

5. **Inform the team** that credentials were compromised

## ✓ Verification Steps

After making changes, verify security:

```bash
#!/bin/bash
# save as check-security.sh and run before commit

echo "🔒 Security Verification"

# 1. Check for hardcoded URLs
echo "→ Checking for hardcoded URLs..."
if grep -r "supabase\.co\|sentry\.io" lib/ | grep -v "String.fromEnvironment"; then
  echo "❌ Found hardcoded URLs"
  exit 1
fi

# 2. Check .gitignore enforcement
echo "→ Checking .gitignore enforcement..."
if git check-ignore .dart_define/dev.json | grep -q .; then
  echo "✓ .dart_define/dev.json is properly ignored"
else
  echo "❌ .dart_define/dev.json is NOT ignored"
  exit 1
fi

# 3. Check for .env files
echo "→ Checking for .env files..."
if [[ -f .env ]]; then
  echo "❌ Found .env file (should be git-ignored)"
  exit 1
fi

# 4. Run analysis
echo "→ Running Flutter analysis..."
flutter analyze || exit 1

echo "✓ Security verification passed!"
```

Salve como `check-security.sh` e execute:
```bash
chmod +x check-security.sh
./check-security.sh
```

## ✓ Team Practices

### For Team Leads:
- ✓ Review PRs for hardcoded credentials
- ✓ Require `.dart_define/dev.json` setup before onboarding
- ✓ Run periodic `git log` scans for accidental commits
- ✓ Rotate credentials quarterly

### For All Developers:
- ✓ Always use `make run-dev` (never hardcode)
- ✓ Never share `.dart_define/*.json` files
- ✓ Use `.example` files for documentation
- ✓ Report security issues in private (don't open public issues)

## References

- [OWASP: Secrets Management](https://cheatsheetseries.owasp.org/cheatsheets/Secrets_Management_Cheat_Sheet.html)
- [12 Factor App: Config](https://12factor.net/config)
- [Git Secrets Detection](https://github.com/Yelp/detect-secrets)
- [Pre-commit Hooks](https://pre-commit.com/)

---

**Questions?** Contact your team lead or security champion.
