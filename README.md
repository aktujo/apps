# aktujo apps

**aktujo for desktop and mobile – scan, file, find.** A [falkOSS](https://falkoss.org) project.

The apps of [aktujo](https://github.com/aktujo/aktujo): a person's archive on their devices – documents with their
versions, folders, kinds and fields, search and the bin – end-to-end encrypted and kept in step between devices. One
Flutter app for macOS, iOS, Linux, Android and Windows, built on aktujo's workspace (`aktujo-service`, MIT), which the program
aktujo uses as well, and on [kernoid's app kit](https://github.com/kernoid/kernoid/tree/main/kit/flutter): its shell,
its design system and its key store. The design is
[RFC 0012](https://github.com/aktujo/aktujo/blob/main/docs/rfc/0012-on-kernoid.md).

aktujo is at its beginning: the apps keep an archive on the device – its spaces, folders and documents – and sync and
share spaces through a relay, a kernoid: invitations with what they allow, joining, members, the recovery code. Kinds of
documents are the space's own – made in the app, imported from a file or taken from a catalog of templates (the official
one, [aktujo/catalog](https://github.com/aktujo/catalog), and others) – with their fields, confirmed or suggested. Paper
is scanned with the camera – or from images – into one PDF: the sheet found and its perspective corrected, turned,
straightened, trimmed, grey or black and white (`aktujo-scan`). A space is exported as a ZIP – saved on a computer,
shared from a phone – and read back in as a new space. Their page will be [aktujo.app](https://aktujo.app); until then
the website is [aktujo.org](https://aktujo.org).

A document opens in the app – PDFs drawn by [hayro](https://github.com/LaurenzV/hayro) in Rust, and images – or in another
app of the system. The licences of everything in the app are in its settings.

An archive of an earlier app is not read; its folder is left alone.

## Install

Each [release](https://github.com/aktujo/apps/releases) has the app for macOS (Apple silicon), Windows (x64), Linux (x64,
arm64) and Android (arm64).

1. Download the package for your platform and `SHA256SUMS`.
2. Check the download: `sha256sum -c SHA256SUMS --ignore-missing` (on macOS `shasum -a 256 -c SHA256SUMS
   --ignore-missing`). Where it was built, from which commit and by which workflow, GitHub's `gh` says:
   `gh attestation verify <package> --repo aktujo/apps`.
3. Unpack it and start `aktujo`; on Android open the APK.

The packages are not signed by a developer account (**OPEN**), so they are for testing. macOS stops an app downloaded from
the internet: allow it under *System Settings → Privacy & Security*. Windows SmartScreen asks once: *More info → Run
anyway*. Android asks whether the app you opened the APK with may install others, and it takes a later package only after
the app is removed – **with its archive**: export your spaces before, or have them on another device.

## Files you did not make

A file can be made to take all memory or endless time, and it may come from anyone who shares a space with you. aktujo's
own programs read and draw each file in a process of its own that can be ended. An app cannot do that: iOS lets no app
start a program, and the program of a Flutter app is Flutter's. So here

- the text of a document is read **within the app**, one document after the other. A damaged file is an error and no more;
  one made for it can still keep the reading busy – the documents after it then wait – or end the app. A document at which
  the app ended three times is not read again until you ask for it (*Read again* on its page);
- a PDF is shown with the limits of kernoid's kit: one page at a time, with a limit for memory, time and size. What goes
  beyond is not shown, and the app goes on ([kernoid's app kit](https://github.com/kernoid/kernoid/blob/main/docs/app-kit.md));
- images and the pages of a scan are drawn within the app, without a limit for time;
- to be shown, a version is written – readable – into the app's temporary folder, and removed when you close it. What
  another app was given is removed at the next start.

What aktujo's program or its server has read is not read here again: in a space with files from people you do not trust, let
one of them read first. More in aktujo's
[Build it in](https://github.com/aktujo/aktujo/blob/main/docs/embedding.md#files-you-did-not-make).

## Layout

| Path | What |
|---|---|
| `lib/` | the app: kernoid's shell with aktujo's documents (`main.dart`), in aktujo's look (`brand.dart`) |
| `packages/aktujo_documents/` | the documents as a feature for any app on kernoid's shell: the archive in Dart, opening it, the pages, their texts in English and German |
| `rust/` | the app's one native library (`aktujo_bridge`): kernoid's bridge and the program `aktujo` – `src/archive.rs` translates `aktujo-service`, `src/program.rs` answers in JSON; a workspace of its own with exact, permissive dependencies |
| `rust_builder/` | the build hook that builds `rust/` into the app on each platform, the licences of what is in it, and the key store for Android |
| `integration_test/` | the app with its real Rust side, on a device |

## Development

You need Flutter and Rust through [rustup](https://rustup.rs), which takes the version in `rust/rust-toolchain.toml`; no
CocoaPods, and on Linux `libgtk-3-dev`. aktujo's crates come from crates.io, kernoid's kit
from its repository at a release's tag.

To build against a checkout of aktujo instead, add a `.cargo/config.toml`, not tracked, with `[patch.crates-io]`
entries for aktujo's crates; for a checkout of kernoid's kit, a `pubspec_overrides.yaml` here and in
`packages/aktujo_documents/` that names its packages by path.

The tests of synchronising run beside kernoid's own relay, as a program:
`cargo install kernoid-relay --version 0.14.1 --locked --no-default-features --features program` – or name one with
`KERNOID_RELAY`.

```sh
flutter pub get
flutter run -d macos                          # or ios, android, linux, windows
scripts/l10n.py && (cd packages/aktujo_documents && flutter gen-l10n)    # after changing texts
(cd rust && cargo fmt --check && cargo clippy --locked --all-targets -- -D warnings && cargo deny check)
(cd rust && ../scripts/test-relay.sh cargo test --locked)
scripts/licenses.py                           # after changing rust/Cargo.lock
dart format --output=none --set-exit-if-changed lib integration_test test packages rust_builder/hook && flutter analyze
(cd packages/aktujo_documents && flutter test)
# The app on this machine, with a relay beside it for the test of synchronising (skipped without one):
scripts/test-relay.sh sh -c 'flutter test integration_test -d macos --dart-define=AKTUJO_TEST_RELAY=$AKTUJO_TEST_RELAY \
  --dart-define=AKTUJO_TEST_FOUNDING_KEY=$AKTUJO_TEST_FOUNDING_KEY'
# The same tests in the app as it is released, optimised; the results are printed, and the app stays open:
flutter build macos --release -t integration_test/app_test.dart && build/macos/Build/Products/Release/aktujo.app/Contents/MacOS/aktujo
# The same tests without a window – on a locked screen macOS draws none, and the tests above wait for ever. The Rust
# side is real, the app as it is built is not checked (on Linux the library ends in .so):
(cd rust && cargo build --locked)
scripts/test-relay.sh sh -c 'flutter test test --dart-define=AKTUJO_TEST_RELAY=$AKTUJO_TEST_RELAY \
  --dart-define=AKTUJO_TEST_FOUNDING_KEY=$AKTUJO_TEST_FOUNDING_KEY \
  --dart-define=AKTUJO_LIBRARY=$PWD/rust/target/debug/libaktujo_bridge.dylib'
```

## Releasing

The apps share aktujo's version numbers: each release of aktujo is followed by one of the apps with the same number, a correction
of the apps alone takes the next one. Raise the version in `pubspec.yaml`, `packages/aktujo_documents/pubspec.yaml`, `rust_builder/pubspec.yaml` and
`rust/Cargo.toml`, run `flutter pub get` and `cargo check --manifest-path rust/Cargo.toml` for the lock files, and give it a
section in [CHANGELOG.md](CHANGELOG.md) – `scripts/release-check.sh X.Y.Z` says what is missing. Then tag the commit of `main` `vX.Y.Z`. Once CI passed for the commit and the maintainer approves the
environment `release`, `release.yml` puts the packages for macOS, Windows, Linux and Android on GitHub. They are not
signed by a developer account; iOS and the app stores are **OPEN**.

## Licence

[MIT](LICENSE), so the apps can be published in the app stores; an SPDX header in every source file
([REUSE](https://reuse.software)). Space Mono is OFL-1.1; the app icons are copies from [aktujo/brand](https://github.com/aktujo/brand) under CC BY-ND 4.0. The brand
(name, logo, marks) is not covered by any licence. Contributing: [CONTRIBUTING.md](CONTRIBUTING.md).

© 2026 falkOSS – Falcon Lake Open Source Software gUG (haftungsbeschränkt) i. G. and the aktujo contributors
