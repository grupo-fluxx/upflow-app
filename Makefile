.PHONY: help run-dev run-staging run-prod build-apk-prod build-ios-prod clean analyze format test

help:
	@echo "Upflow App — Flutter Development Commands"
	@echo ""
	@echo "Development:"
	@echo "  make run-dev          — Run app with dev flavor"
	@echo "  make run-staging      — Run app with staging flavor"
	@echo "  make run-prod         — Run app with prod flavor"
	@echo ""
	@echo "Build:"
	@echo "  make build-apk-prod   — Build APK for production"
	@echo "  make build-ios-prod   — Build iOS app for production"
	@echo ""
	@echo "Quality:"
	@echo "  make analyze          — Run Dart analyzer"
	@echo "  make format           — Format code"
	@echo "  make test             — Run tests"
	@echo "  make clean            — Clean build artifacts"
	@echo ""

run-dev:
	flutter run --flavor dev --dart-define-from-file=.dart_define/dev.json

run-staging:
	flutter run --flavor staging --dart-define-from-file=.dart_define/staging.json

run-prod:
	flutter run --flavor prod --dart-define-from-file=.dart_define/prod.json

build-apk-prod:
	flutter build apk --flavor prod --dart-define-from-file=.dart_define/prod.json

build-ios-prod:
	flutter build ios --flavor prod --dart-define-from-file=.dart_define/prod.json

analyze:
	flutter analyze

format:
	dart format .

test:
	flutter test

clean:
	flutter clean
	rm -rf build/
	rm -rf .dart_tool/
