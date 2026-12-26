# Contributing to aktujo's apps

Thank you for helping. The rules for every aktujo repository – sign-off, licences, everything included, no
telemetry – are in the [organisation's CONTRIBUTING.md](https://github.com/aktujo/.github/blob/main/CONTRIBUTING.md).
This file adds how to work on this one.

## Build and test

[README.md](README.md#development) has what you need and every check; put `~/.cargo/bin` first on `PATH`. After changing
`rust/Cargo.lock` also run `scripts/check-age.py`.

The archive is aktujo's workspace (`aktujo-service` on crates.io); `rust/src/` only translates it for Dart. A change the archive
needs belongs in [aktujo/aktujo](https://github.com/aktujo/aktujo), one of the shell, the widgets or the key store in
[kernoid/kernoid](https://github.com/kernoid/kernoid). Texts of the app's own go into
`packages/aktujo_documents/l10n/documents_en.arb` and `documents_de.arb`; those it shares with aktujo's web app and
terminal interface come from `aktujo-i18n` and are changed in aktujo/aktujo. Colours, fonts and the icons come from
[aktujo/brand](https://github.com/aktujo/brand) only – copied, never drawn or edited here.
