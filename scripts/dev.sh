#!/bin/bash

# Upflow App Development Script
# Usage: ./scripts/dev.sh [chrome|web|android|ios|test|lint]

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEFINE_FILE="$SCRIPT_DIR/.dart_define/dev.json"

if [ ! -f "$DEFINE_FILE" ]; then
    echo "❌ Error: $DEFINE_FILE not found"
    exit 1
fi

case "${1:-chrome}" in
    chrome|web)
        echo "🚀 Running on Chrome..."
        flutter run -d chrome --dart-define-from-file="$DEFINE_FILE"
        ;;
    android)
        echo "🚀 Running on Android..."
        flutter run -d android --dart-define-from-file="$DEFINE_FILE"
        ;;
    ios)
        echo "🚀 Running on iOS..."
        flutter run -d ios --dart-define-from-file="$DEFINE_FILE"
        ;;
    test)
        echo "🧪 Running tests..."
        flutter test
        ;;
    lint)
        echo "📋 Running linter..."
        flutter analyze
        ;;
    analyze)
        echo "📊 Running code analysis..."
        dart analyze
        ;;
    *)
        echo "Usage: $0 [chrome|web|android|ios|test|lint|analyze]"
        echo ""
        echo "Examples:"
        echo "  $0              # Run on Chrome (default)"
        echo "  $0 web         # Run on web"
        echo "  $0 android     # Run on Android emulator"
        echo "  $0 ios         # Run on iOS simulator"
        echo "  $0 test        # Run tests"
        echo "  $0 lint        # Run linter"
        exit 1
        ;;
esac
