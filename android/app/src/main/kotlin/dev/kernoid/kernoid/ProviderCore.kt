// SPDX-License-Identifier: MIT
package dev.kernoid.kernoid

import android.content.Context

/**
 * Hands the JVM to rustls-platform-verifier, through which the Rust side checks a relay's certificate against
 * Android's trust store. The function is kernoid_bridge's, in the app's own library, and is found by the name of this
 * class: hence kernoid's package and kernoid's name (kit/flutter/kernoid_bridge/rust/src/provider/jni.rs there).
 */
object ProviderCore {
    @Volatile private var loaded = false

    /** Once per process, before the first connection. */
    fun ready(context: Context) {
        if (loaded) return
        synchronized(this) {
            if (loaded) return
            System.loadLibrary("aktujo_bridge")
            init(context.applicationContext)
            loaded = true
        }
    }

    @JvmStatic private external fun init(context: Context)
}
