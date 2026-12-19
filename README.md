# Pocket Business OS

An offline-first Android business management application built with Flutter.

## Stage 1

This repository starts with the application foundation: a responsive dashboard, business onboarding, working bottom navigation, and a local-first structure. Financial figures shown in the initial dashboard are empty-state values until the user records real transactions; no sample revenue is presented as real business data.

## Requirements

- Flutter stable
- Dart SDK compatible with the Flutter SDK

## Run

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Architecture

- `lib/app`: application shell, theme and navigation
- `lib/features`: feature modules
- `lib/core`: shared utilities and domain primitives
- `test`: automated tests

## Product principles

Offline-first, workspace-scoped data, integer minor-unit money values, explicit synchronization, and no fabricated financial records.
