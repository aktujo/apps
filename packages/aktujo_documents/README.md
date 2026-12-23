<!-- SPDX-License-Identifier: MIT -->
# aktujo_documents

aktujo's documents as a feature of an app on [kernoid's shell](https://github.com/kernoid/kernoid/tree/main/kit/flutter):
spaces, files and scans, folders, kinds and catalogs, search, export and import, sync and sharing. It works on the
device, before anyone signs in.

```dart
Future<void> main() => runKernoidApp(features: [DocumentsFeature()], library: 'aktujo_bridge');
```

- `lib/src/archive.dart` – the archive in Dart: every method calls the program `aktujo` in the app's native library
  (`rust/src/program.rs`) with JSON. The app's library has to register it (`rust/src/lib.rs`).
- `lib/src/opening.dart` – the data folder and its key, kept in the system's key store.
- `lib/src/pages/` – the pages, on `kernoid_ui`: no Material, no Cupertino.
- `l10n/` – this package's own texts, English and German; `scripts/l10n.py` joins them with those shared with aktujo's
  web app (`aktujo-locales`).
