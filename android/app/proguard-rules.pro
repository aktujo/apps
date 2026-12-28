# SPDX-License-Identifier: MIT
# What only native code calls, kept through shrinking: kernoid's entry for the JVM (JNI) and the Kotlin part of
# rustls-platform-verifier, which the Rust side checks certificates with on Android.
-keep class dev.kernoid.kernoid.ProviderCore { native <methods>; }
-keep, includedescriptorclasses class org.rustls.platformverifier.** { *; }
