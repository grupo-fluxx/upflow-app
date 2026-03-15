# Development Setup — Upflow App

Guia passo a passo para configurar o ambiente de desenvolvimento local.

## Pré-requisitos

- **Flutter:** 3.6+ ([instalação](https://flutter.dev/docs/get-started/install))
- **Dart:** 3.6+ (incluído no Flutter)
- **Git:** Para versionamento
- **Xcode:** (macOS/iOS) Versão 14+
- **Android Studio:** (Android) Com Gradle configurado
- **Supabase CLI:** (opcional, para migrações de banco de dados)

Verifique instalações:
```bash
flutter --version
dart --version
git --version
```

## 1. Clone e Setup Inicial

```bash
# Clone o repositório
git clone <your-repo-url>
cd upflow-app

# Instale dependências
flutter pub get
```

## 2. Configurar Credenciais (CRÍTICO)

### Passo A: Criar arquivo de configuração

```bash
# Copie o template de desenvolvimento
cp .dart_define/dev.json.example .dart_define/dev.json

# Abra o arquivo com seu editor
nano .dart_define/dev.json
```

### Passo B: Obter credenciais Supabase

1. Abra [Supabase Dashboard](https://app.supabase.com)
2. Selecione seu projeto (ou crie um novo)
3. Vá para **Settings > API**
4. Copie:
   - **Project URL** → `SUPABASE_URL`
   - **anon public key** → `SUPABASE_ANON_KEY`
5. Salve o arquivo

**Exemplo:**
```json
{
  "FLAVOR": "dev",
  "SUPABASE_URL": "https://your-project.supabase.co",
  "SUPABASE_ANON_KEY": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "SENTRY_DSN": "",
  "POSTHOG_API_KEY": "",
  "POSTHOG_HOST": "https://app.posthog.com",
  "ONESIGNAL_APP_ID": "",
  "REVENUECAT_IOS_PUBLIC_KEY": "",
  "REVENUECAT_ANDROID_PUBLIC_KEY": ""
}
```

⚠️ **NUNCA commit este arquivo** — está no `.gitignore` por razão de segurança!

## 3. Executar o App

### Via Makefile (recomendado)

```bash
make run-dev
```

### Manualmente

```bash
flutter run --flavor dev --dart-define-from-file=.dart_define/dev.json
```

### Especificar dispositivo

```bash
flutter devices  # List available devices
flutter run --flavor dev --dart-define-from-file=.dart_define/dev.json -d <device_id>
```

## 4. Verificações de Código

Antes de commitar, execute:

```bash
# Análise estática
flutter analyze

# Formatação
dart format .

# Testes (se existirem)
flutter test
```

Ou use o atalho:

```bash
make analyze
make format
make test
```

## 5. Estrutura do Projeto

```
lib/
├── main.dart                    # App entry, inicializações
├── app/app.dart                 # Root widget, routing, analytics
├── core/
│   ├── auth/                    # Autenticação Supabase
│   ├── routing/                 # GoRouter configuration
│   ├── config/                  # AppConfig, AppFlavor
│   ├── analytics/               # PostHog
│   ├── notifications/           # OneSignal
│   └── l10n/                    # Localização (pt-BR, en, es)
├── features/                    # Feature modules
│   ├── auth/
│   ├── home/
│   ├── sleep/
│   ├── mind/
│   ├── player/
│   └── ... (outros)
├── supabase/                    # Supabase config, migrations
└── theme.dart                   # Design system
```

## 6. Conventions

### Imports
```dart
// Organize imports: dart → flutter → packages → local
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upflow_1/core/config/app_config.dart';
```

### Providers (Riverpod)
```dart
// Use autoDispose para queries caras
final expensiveDataProvider = FutureProvider.autoDispose<Data>((ref) async {
  return await fetchData();
});

// StateProvider para UI state local
final isLoadingProvider = StateProvider<bool>((ref) => false);
```

### Widgets
- Use `ConsumerWidget` ao invés de `StatelessWidget` se acessar providers
- Use `ConsumerStatefulWidget` se precisar de state local + providers
- Widgets de apresentação vão em `presentation/` folder

### Error Handling
```dart
// Use Result pattern ou .when() de FutureProvider
final data = ref.watch(myProvider);

data.when(
  data: (value) => MyContent(data: value),
  loading: () => const LoadingShimmer(),
  error: (err, st) => ErrorDisplay(error: err),
);
```

## 7. Hot Reload e Hot Restart

```bash
# Hot Reload (preserva state, mais rápido)
# Press 'r' in terminal

# Hot Restart (reinicia app, limpa state)
# Press 'R' in terminal

# Se Hot Reload não funcionar:
flutter run --no-fast-start
```

## 8. Debugging

### Print Logs
```dart
debugPrint('My message'); // Visto no console do Flutter
```

### Breakpoints (Android Studio / VS Code)
1. Abra o arquivo `.dart`
2. Clique na linha para criar breakpoint
3. Execute `flutter run` com debug
4. A execução pausará no breakpoint

### DevTools (Riverpod, Widget Tree, Performance)
```bash
flutter pub global activate devtools
devtools
```

Então:
1. Execute seu app: `flutter run`
2. No console, encontre a URL do DevTools
3. Abra em um navegador

## 9. Linting e Análise

O projeto usa as regras padrão do Flutter. Configure seu IDE para análise automática:

### VS Code
```json
// .vscode/settings.json
{
  "dart.analyzeOnSave": true,
  "dart.analyzeOnSaveTimeout": 2000
}
```

### Android Studio
- Settings > Languages & Frameworks > Dart > Enable Dart Support

## 10. Troubleshooting

### "Cannot open .dart_define/dev.json"
```bash
# Crie o arquivo
cp .dart_define/dev.json.example .dart_define/dev.json
# Edite com suas credenciais
```

### "Supabase not initialized"
Verifique que `.dart_define/dev.json` tem `SUPABASE_URL` e `SUPABASE_ANON_KEY` válidas.

### "Flutter is not in your PATH"
```bash
# Adicione Flutter ao PATH (macOS/Linux)
export PATH="$PATH:~/flutter/bin"
```

### Hot Reload não funciona
```bash
flutter clean
flutter pub get
flutter run --no-fast-start
```

### Build falha
```bash
flutter clean
flutter pub get
flutter analyze  # Verificar erros
```

## 11. Recursos

- **Flutter Docs:** https://flutter.dev/docs
- **Riverpod Guide:** https://riverpod.dev
- **Supabase Docs:** https://supabase.com/docs
- **GoRouter:** https://pub.dev/packages/go_router
- **Projeto CLAUDE.md:** Veja regras do projeto em `/CLAUDE.md`

## 12. Próximas Etapas

1. ✓ Configurar `.dart_define/dev.json`
2. ✓ Executar `make run-dev`
3. Explorar a estrutura em `lib/features/`
4. Ler as stories em `docs/stories/` para entender o que está em desenvolvimento
5. Abra um issue ou PR com perguntas!

---

**Precisa de ajuda?** Confira `SECURITY.md` para segurança e credenciais, ou `CLAUDE.md` para patterns do projeto.
