# TBC Screening App — Developer Makefile
# Toolchain pinned in .fvmrc: Flutter 3.24.5 (Dart 3.5.4)
#
# Notes:
#   - Always run via FVM (`fvm flutter ...`) to match .fvmrc.
#   - Run `make verify` (analyze + test) before building a release.
#   - Web deploys via Firebase Hosting (`make deploy-web`).

FLUTTER_VERSION := 3.24.5
FVM := fvm flutter

.DEFAULT_GOAL := help

.PHONY: help version get clean format analyze test verify \
	run-web build-web deploy-web build-apk build-appbundle

help:
	@echo "TBC Screening App — Available Targets (FVM Flutter $(FLUTTER_VERSION) / Dart 3.5.4)"
	@echo ""
	@echo "  General / Quality:"
	@echo "    make version          Show active FVM Flutter/Dart version"
	@echo "    make get              Install dependencies (fvm flutter pub get)"
	@echo "    make clean            Clean build artifacts and re-fetch deps"
	@echo "    make format           Format Dart code (fvm dart format lib test)"
	@echo "    make analyze          Run static analysis (fvm flutter analyze)"
	@echo "    make test             Run unit & widget tests (fvm flutter test)"
	@echo "    make verify           Run analyze + test gate before release"
	@echo ""
	@echo "  Web:"
	@echo "    make run-web          Run app on Chrome (fvm flutter run -d chrome)"
	@echo "    make build-web        Build release web bundle (build/web)"
	@echo "    make deploy-web       Build web & deploy to Firebase Hosting"
	@echo ""
	@echo "  Mobile Builds:"
	@echo "    make build-apk        Build Android release APK"
	@echo "    make build-appbundle  Build Android release App Bundle (AAB)"

# --- General / Quality ---

version:
	$(FVM) --version

get:
	$(FVM) pub get

clean:
	$(FVM) clean
	$(FVM) pub get

format:
	fvm dart format lib test

analyze:
	$(FVM) analyze

test:
	$(FVM) test

verify: analyze test

# --- Web ---

run-web:
	$(FVM) run -d chrome

build-web:
	$(FVM) build web --release

deploy-web: build-web
	firebase deploy --only hosting

# --- Mobile Builds ---

build-apk: verify
	$(FVM) build apk --release

build-appbundle: verify
	$(FVM) build appbundle --release
