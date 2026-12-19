// SPDX-License-Identifier: MIT
import 'package:aktujo/main.dart' as app;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// The spike of kernoid RFC 0011, 4 in aktujo's app: kernoid's shell starts without an account, and aktujo's archive –
/// its part of the one native library – answers through kernoid's programCall.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the archive opens on the device and founds a space', (tester) async {
    await app.main();
    await until(tester, find.byKey(const ValueKey('spaces')));
    final before = find.textContaining('Space ').evaluate().length;
    await tester.tap(find.byKey(const ValueKey('found-space')));
    await until(tester, find.text('Space ${before + 1}'));
    expect(find.text('Space ${before + 1}'), findsOneWidget);
    expect(find.text('0 documents'), findsWidgets);
  });
}

/// Pumps until [finder] finds something, for up to 30 seconds.
Future<void> until(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 300 && finder.evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(finder, findsWidgets);
}
