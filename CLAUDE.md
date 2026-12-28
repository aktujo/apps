<!-- SPDX-License-Identifier: MIT -->
# CLAUDE.md – aktujo apps

Rules for working in this repository. This file is public: nothing personal goes here.

## What this is

The apps of aktujo – one Flutter app for macOS, iOS, Linux, Android and Windows, with a Rust side on aktujo's workspace
(`aktujo-service`, MIT) and kernoid's app kit (kernoid/kernoid, `kit/flutter/`, MIT). A falkOSS project. The design is RFC
0012 in aktujo/aktujo; the README has the layout and the checks.

## Principles

- **Everything included:** one edition, every feature free; no paid tiers, licence keys or unlocks.
- **No telemetry.** Only connections that are technically needed or that users start themselves.
- **On the workspace only:** the archive is `aktujo-service`'s; `rust/src/` translates it for Dart and nothing more. No code of
  aktujo's program (API, terminal interface, command line), which is AGPL, and none of kernoid's relay: the
  tests run its program beside the app (`scripts/test-relay.sh`).
- **On kernoid's kit:** pages are built from `kernoid_ui` – no Material, no Cupertino – and work before anyone signs in.
  What the kit has is used, not built again: its texts (`AppLocalizations`), notes (`KToast`), errors and empty pages
  (`ErrorView`, `EmptyView`), formats (`kernoid_shell/app/format.dart`). PDFs and images are shown by its viewer (`kernoid_files`,
  through `viewing.dart`). What it lacks is asked of kernoid, not copied; the key store for Android is the one exception
  (`rust_builder/`).
- **Pure:** no kinds of documents or rules built in – as in aktujo itself.
- The same functions on every platform; mobile can do what desktop can.

## Licences

- Everything here: **MIT**, an SPDX header in every own source file; REUSE checked in CI. Space Mono (`assets/fonts/`) OFL-1.1.
- The app icons (`macos/…/AppIcon.appiconset/`, `ios/…/AppIcon.appiconset/`, `android/…/mipmap-*/ic_launcher.png`,
  `windows/runner/resources/app_icon.ico`) are copies of `apps/` in aktujo/brand under CC BY-ND 4.0 – update them by
  copying, never edit them here.
- Dependencies stay permissive: `cargo deny` for Rust (`rust/deny.toml`).
- The app brings the licences of what is in it: Flutter collects those of the Dart packages, `scripts/licenses.py` writes
  those of the native library and of Space Mono as `licenses.toml` says – again after changing `rust/Cargo.lock`; CI
  compares. What a crate builds from C (SQLCipher, OpenSSL) has to be named there by hand.

## Rules

- English in code, docs and commits; commits signed off (`git commit -s`).
- No personal data in tracked files (names, paths like `/Users/…`, hostnames, keys, passwords).
- Claims need a source; unverified statements are marked **OPEN**.
- Dependencies exact (`=x.y.z` in `rust/Cargo.toml`, `pubspec.lock` checked in) and at least 14 days old –
  `scripts/check-age.py` after changing `rust/Cargo.lock`.
- Own code first (falkoss/starterpack, `docs/practices.md`): what comes from outside the falkOSS stack stands in
  `dependencies.toml` with its reason; `OPEN:` begins the reason of what is still to be decided or replaced.
- What changes for those who use the app stands in `CHANGELOG.md` under Unreleased.
- The app has one native library, `rust/`: it re-exports `kernoid_bridge` and registers the program `aktujo`. A new
  function is a method in `rust/src/archive.rs`, a line in the table of `rust/src/program.rs` and a method of `Archive`
  in `packages/aktujo_documents/lib/src/archive.dart`; there is nothing to generate.
- Strings: the package's own in `packages/aktujo_documents/l10n/documents_en.arb` and `documents_de.arb` (English is the
  source); the texts shared with aktujo's web app and terminal interface come from the crate `aktujo-i18n`
  (`docAdded` for its `doc.added`). Change them there, not here. `scripts/l10n.py` writes `lib/src/l10n/documents_*.arb`
  of the package from both (generated – never edit them), then `flutter gen-l10n` there; an own key that is a shared one
  too is an error.
- aktujo's look: colours and Space Mono from aktujo/brand (`lib/brand.dart`); the accent on dark only for areas, never
  for small text.
- Platforms as falkOSS builds them: macOS 27 on Apple silicon, iOS 27, Android 13 (API 33) on arm64, Windows 11 on
  x64, Linux on x64 and arm64.
- Dart lines up to 120 characters, like the Rust side.

## Building – what is not obvious

- `aktujo-service` comes from crates.io, exact, in the version of aktujo's release; kernoid's kit from git at a
  release's tag, `kernoid_bridge` in `rust/Cargo.toml` at the same one. Their crates are not held to the two weeks
  (`scripts/check-age.py`, `OWN`). To build against checkouts, README.md, Development; the `[patch]` belongs into
  `.cargo/config.toml` at the root.
- The kit's packages refer to each other by path: `pubspec.yaml` names all of them in `dependency_overrides`.
- `rust/` is built by a build hook, `rust_builder/hook/build.dart` (kernoid/kernoid, `docs/app-kit.md`): always optimised,
  only for the processors falkOSS builds for, in `.dart_tool/hooks_runner/shared/aktujo_bridge/build/cargo`. Flags for Rust
  go into `CARGO_ENCODED_RUSTFLAGS`; the hook does not see `RUSTFLAGS`.
- Rust is pinned in `rust/rust-toolchain.toml`, which rustup reads only in `rust/`: run cargo there.
- The key of the data folder is kept by kernoid's `KeyStore` (`packages/aktujo_documents/lib/src/opening.dart`) and
  handed to the workspace on opening. On macOS it is in the login keychain; on Android `KeyStorePlugin.java` in
  `rust_builder/` keeps it, a copy of `kernoid_native`'s that is updated by copying.
- The native library holds one archive at a time: opening another folder closes the one before.
- OpenSSL is built for SQLCipher, configured with the Perl on the `PATH`.
- On Android certificates are checked through the JVM, which the Rust side is handed before the first connection
  (`MainActivity.kt`, `ProviderCore.kt`); the version of rustls-platform-verifier in `android/app/build.gradle.kts` has to
  be that of `rust/Cargo.lock`, or Gradle stops.
- Names of files come from whoever shares a space: `safeFileName` before one becomes a path.

## Checks

README.md, Development; `scripts/check-age.py` after changing `rust/Cargo.lock`.
