.PHONY: help dev-chrome dev-web dev-android dev-ios clean build-web run-lint run-tests setup

# Colors for output
BLUE := \033[0;34m
GREEN := \033[0;32m
NC := \033[0m # No Color

help:
	@echo "$(BLUE)Upflow App - Development Commands$(NC)"
	@echo ""
	@echo "$(GREEN)Development:$(NC)"
	@echo "  make dev-chrome      Run app on Chrome (web)"
	@echo "  make dev-web         Run app on web (default browser)"
	@echo "  make dev-android     Run app on Android emulator"
	@echo "  make dev-ios         Run app on iOS simulator"
	@echo ""
	@echo "$(GREEN)Quality:$(NC)"
	@echo "  make run-lint        Run Flutter linter"
	@echo "  make run-tests       Run all tests"
	@echo "  make run-analyze     Run code analysis"
	@echo ""
	@echo "$(GREEN)Build:$(NC)"
	@echo "  make build-web       Build web production"
	@echo "  make build-apk       Build Android APK"
	@echo "  make build-ios       Build iOS IPA"
	@echo ""
	@echo "$(GREEN)Maintenance:$(NC)"
	@echo "  make clean           Clean build artifacts"
	@echo "  make setup           Get packages and setup"
	@echo ""

# Development targets
dev-chrome:
	@echo "$(BLUE)Starting app on Chrome...$(NC)"
	flutter run -d chrome --dart-define-from-file=.dart_define/dev.json

dev-web:
	@echo "$(BLUE)Starting app on web...$(NC)"
	flutter run -d web --dart-define-from-file=.dart_define/dev.json

dev-android:
	@echo "$(BLUE)Starting app on Android...$(NC)"
	flutter run -d android --dart-define-from-file=.dart_define/dev.json

dev-ios:
	@echo "$(BLUE)Starting app on iOS...$(NC)"
	flutter run -d ios --dart-define-from-file=.dart_define/dev.json

# Quality targets
run-lint:
	@echo "$(BLUE)Running Flutter linter...$(NC)"
	flutter analyze

run-tests:
	@echo "$(BLUE)Running tests...$(NC)"
	flutter test

run-analyze:
	@echo "$(BLUE)Running code analysis...$(NC)"
	dart analyze

# Build targets
build-web:
	@echo "$(BLUE)Building web production...$(NC)"
	flutter build web --dart-define-from-file=.dart_define/prod.json

build-apk:
	@echo "$(BLUE)Building Android APK...$(NC)"
	flutter build apk --dart-define-from-file=.dart_define/prod.json

build-ios:
	@echo "$(BLUE)Building iOS app...$(NC)"
	flutter build ios --dart-define-from-file=.dart_define/prod.json

# Maintenance targets
clean:
	@echo "$(BLUE)Cleaning build artifacts...$(NC)"
	flutter clean
	rm -rf build/
	rm -rf .dart_tool/

setup:
	@echo "$(BLUE)Setting up project...$(NC)"
	flutter pub get
	@echo "$(GREEN)Setup complete!$(NC)"
