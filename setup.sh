#!/usr/bin/env bash
set -e
flutter create --platforms=windows,macos,linux --project-name qahramonlar_jangi .
rm -f test/widget_test.dart
flutter pub get
case "$(uname -s)" in
  Darwin) flutter run -d macos ;;
  *)      flutter run -d linux ;;
esac
