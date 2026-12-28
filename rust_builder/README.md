<!-- SPDX-License-Identifier: MIT -->
# aktujo_bridge

Builds the app's native library (`rust/`) with Flutter on every platform – a build hook, `hook/build.dart`, with the
builder of `kernoid_bridge` – and keeps values in the Android Keystore for kernoid's `KeyStore` (`KeyStorePlugin.java`,
a copy of `kernoid_native`'s). `licenses/rust.txt` has the licences of what is in the library, written by
`scripts/licenses.py`.
