// SPDX-License-Identifier: MIT
package app.aktujo.aktujo

import dev.kernoid.kernoid.ProviderCore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Before Dart's first connection: certificates are checked through the JVM.
        ProviderCore.ready(applicationContext)
    }
}
