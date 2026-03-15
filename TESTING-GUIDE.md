# 🧪 Guia de Testes — Upflow App

## Quick Start

```bash
cd /Users/joao/Downloads/upflow-app

# 1. Instalar dependências
flutter pub get

# 2. Escolher opção de execução:

# Web (Chrome)
flutter run -d chrome

# Desktop (macOS)
flutter run -d macos

# iOS (Simulator)
open -a Simulator
flutter run -d iPhone
```

---

## 🧪 Testes Unitários

### Rodar todos os testes
```bash
flutter test
```

### Rodar testes específicos

**Sprint 1 Tests:**

```bash
# Token Refresh Service (11 cases)
flutter test test/core/auth/token_refresh_service_test.dart

# Mood Value Validation (15 cases)
flutter test test/features/player/data/models/mood_value_test.dart

# RLS Policies (11 scenarios)
flutter test test/supabase/rls/session_logs_rls_test.dart

# Load Test (specifications)
flutter test test/integration/load_test.dart
```

### Com coverage
```bash
flutter test --coverage
lcov --list coverage/lcov.info  # macOS/Linux
```

---

## 🧪 Testes de Features

### 1️⃣ Auth Token Refresh

**Testar localmente:**

1. **Abra a app**
   ```bash
   flutter run -d chrome
   ```

2. **Login** (use um email de teste)
   - Ou use credenciais Supabase dev

3. **Verificar token refresh**
   - Abra Chrome DevTools (F12)
   - Vá para Console
   - Procure logs: `[TokenRefreshService] Token refreshed`
   - Deve aparecer a cada 60 segundos

4. **Verificar secure storage**
   - Tokens devem estar encriptados
   - Sobrevivem app restart

### 2️⃣ RLS Policies

**Testar no Supabase Dashboard:**

1. Abra Supabase Console
2. Navegue para SQL Editor
3. Execute testes de isolamento:

```sql
-- TEST 1: User can see own logs
SELECT * FROM session_logs
WHERE user_id = auth.uid() AND deleted_at IS NULL;

-- TEST 2: User cannot see other users' logs
SELECT * FROM session_logs
WHERE user_id != auth.uid();  -- Should return empty

-- TEST 3: Soft-delete funciona
UPDATE session_logs
SET deleted_at = NOW()
WHERE id = 'log-id';
-- Após isso, SELECT não retorna mais
```

### 3️⃣ Mood After Validation

**Testar na app:**

1. Abra Console do Chrome (F12)
2. Execute em JavaScript:

```javascript
// Teste MoodValue (simular)
const validMood = 3;      // ✅ Válido
const invalidMood = 0;    // ❌ Inválido
const invalidMood2 = 6;   // ❌ Inválido

// Na app, ao logar uma sessão:
// Tentar mood = 3 → ✅ funciona
// Tentar mood = 0 → ❌ erro (StateError)
// Tentar mood = 6 → ❌ erro (StateError)
```

### 4️⃣ Connection Pooling

**Testar depois de habilitar no Supabase:**

```bash
# Rodar load test
k6 run test/integration/load_test_k6.js

# Targets:
# - 100 concurrent users
# - P95 latency < 200ms
# - 0 timeouts
```

---

## 📊 Lint & Code Quality

```bash
# Análise estática
flutter analyze

# Formato
dart format lib test

# Ver issues específicas
flutter analyze --preamble | grep error
```

**Status esperado:** 0 ERRORS

---

## 🔍 Debugging

### Run em modo debug com logging
```bash
flutter run -d chrome -v
```

### DevTools
```bash
flutter pub global activate devtools
devtools
# Abre em http://localhost:9100
```

### Verificar logs
```bash
# macOS
log stream --predicate 'process == "flutter"'

# Android (se usar emulador)
adb logcat
```

---

## 📱 Testar em Dispositivo Real (iOS)

```bash
# Requere Apple Developer Account

# 1. Configurar credenciais
open ios/Runner.xcworkspace

# 2. Em Xcode:
# - Select Team (seu desenvolvedor)
# - Connect dispositivo
# - Select device em Xcode

# 3. Rodar
flutter run -d <seu-dispositivo-id>

# Ver IDs:
flutter devices
```

---

## 🐛 Troubleshooting

### App não inicia
```bash
flutter clean
flutter pub get
flutter run -d chrome
```

### Erro de Supabase
```
Verifique:
- SUPABASE_URL correto
- SUPABASE_ANON_KEY válida
- Firewall/VPN não bloqueando
```

### Erro de Secure Storage
```
iOS: Verificar Info.plist
Android: Verificar AndroidManifest.xml
```

### Erro de RLS
```
Verificar em Supabase Dashboard:
- RLS habilitado para session_logs table
- Políticas criadas corretamente
- User autenticado com UID correto
```

---

## ✅ Checklist Antes de Deployar

- [ ] `flutter analyze` = 0 ERRORS
- [ ] `flutter test` = todos passando
- [ ] `flutter run -d chrome` funciona
- [ ] Login/logout funciona
- [ ] Token refresh logs aparece (a cada 60s)
- [ ] Mood validation funciona (rejeita 0, 6)
- [ ] RLS impede ver dados de outro user
- [ ] Load test P95 < 200ms (em staging)

---

## 📚 Documentação Relacionada

- `DEPLOYMENT-READY-2026-03-15.md` — Checklist pré-deploy
- `RLS-POLICIES.md` — Documentação RLS
- `CONNECTION-POOLING-GUIDE.md` — Setup pooling
- `CLAUDE.md` — Guia arquitetura do projeto

---

## 🎯 Próximas Ações

1. **Testes Locais** ← Você está aqui
2. **Deploy em Staging** (com monitoring)
3. **Load Testing** (K6 em staging)
4. **Deploy em Produção** (com rollback ready)

---

**Happy Testing! 🚀**
