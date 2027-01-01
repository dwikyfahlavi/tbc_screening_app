# TBC Screening App — Developer Makefile
# Toolchain pinned in .fvmrc: Flutter 3.24.5 (Dart 3.5.4)
#
# Notes:
#   - Always run via FVM (`fvm flutter ...`) to match .fvmrc.
#   - Run `make verify` (analyze + test) before building a release.
#   - Web deploys via Firebase Hosting (`make deploy-web`).

FLUTTER_VERSION := 3.24.5
FVM := fvm flutter
FIREBASE_PROJECT := screeningtbc
PREVIEW_CHANNEL ?= preview

.DEFAULT_GOAL := help

.PHONY: help version get clean format analyze test verify \
	run-web build-web firebase-setup deploy-web deploy-web-preview \
	build-apk build-appbundle

help:
	@echo "TBC Screening App — Available Targets (FVM Flutter $(FLUTTER_VERSION) / Dart 3.5.4)"
	@echo ""
	@echo "  General / Quality:"
	@echo "    make version             Show active FVM Flutter/Dart version"
	@echo "    make get                 Install dependencies (fvm flutter pub get)"
	@echo "    make clean               Clean build artifacts and re-fetch deps"
	@echo "    make format              Format Dart code (fvm dart format lib test)"
	@echo "    make analyze             Run static analysis (fvm flutter analyze)"
	@echo "    make test                Run unit & widget tests (fvm flutter test)"
	@echo "    make verify              Run analyze + test gate before release"
	@echo ""
	@echo "  Web & Firebase Hosting:"
	@echo "    make run-web             Run app on Chrome (fvm flutter run -d chrome)"
	@echo "    make build-web           Build release web bundle (build/web)"
	@echo "    make firebase-setup      Sign in & select Firebase project ($(FIREBASE_PROJECT))"
	@echo "    make deploy-web          Verify, build web & deploy to Firebase Hosting"
	@echo "    make deploy-web-preview  Verify, build web & deploy preview channel [PREVIEW_CHANNEL=preview]"
	@echo ""
	@echo "  Mobile Builds:"
	@echo "    make build-apk           Verify & build Android release APK"
	@echo "    make build-appbundle     Verify & build Android release App Bundle (AAB)"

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

# --- Web & Firebase Hosting ---

run-web:
	$(FVM) run -d chrome

build-web:
	$(FVM) build web --release

firebase-setup:
	firebase login
	firebase use $(FIREBASE_PROJECT)

deploy-web: verify build-web
	firebase deploy --only hosting --project $(FIREBASE_PROJECT)

deploy-web-preview: verify build-web
	firebase hosting:channel:deploy $(PREVIEW_CHANNEL) --project $(FIREBASE_PROJECT)

# --- Mobile Builds ---

build-apk: verify
	$(FVM) build apk --release

build-appbundle: verify
	$(FVM) build appbundle --release
