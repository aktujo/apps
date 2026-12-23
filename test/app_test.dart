// SPDX-License-Identifier: MIT
//
// The integration tests without a window, in Flutter's test program, with the Rust side built for this machine
// (README.md, Development). Without a library there is nothing to run them with.
import 'package:flutter_test/flutter_test.dart';

import '../integration_test/app_test.dart' as app;

void main() {
  if (app.library.isEmpty) {
    test('the app without a window', () {}, skip: 'needs --dart-define=AKTUJO_LIBRARY=<the library>');
  } else {
    app.main();
  }
}
