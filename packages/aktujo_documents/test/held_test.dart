// SPDX-License-Identifier: MIT
//
// What is not shown yet, as people see it: on the page of a space, and before a person's documents are deleted. The
// archive is a stand-in here; what the real one does is tested in rust/src/archive.rs.
import 'package:aktujo_documents/src/archive.dart';
import 'package:aktujo_documents/src/l10n/documents_localizations.dart';
import 'package:aktujo_documents/src/pages/documents_page.dart';
import 'package:aktujo_documents/src/pages/sync_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kernoid_l10n/l10n/app_localizations.dart';
import 'package:kernoid_ui/ui.dart';

final _until = DateTime(2031, 5, 4, 12).millisecondsSinceEpoch;

Json _held(int changes) => {
  'changes': changes,
  'until': _until,
  'by': [
    {'name': 'Phone', 'changes': changes, 'until': _until},
    if (changes == 2) {'name': null, 'changes': 1, 'until': _until},
  ],
  'code': 'code-$changes',
};

class _Archive implements Archive {
  /// The answers to removing somebody, in turn; then they are removed.
  final answers = [_held(1), _held(2)];
  final asked = <(String, String?)>[];
  bool removed = false;

  @override
  Future<List<SpaceItem>> spaces() async => [
    SpaceItem.of({
      'id': 's', 'name': 'Home', 'documents': 0, 'trashed': 0, 'relay': 'https://relay.example', //
      'permissions': ['write', 'members', 'purge'], 'waiting': false, 'queued': 0, 'held_back': _held(3),
    }),
  ];

  @override
  Future<List<MemberItem>> members({required String space}) async => [
    for (final (id, name) in [('me', 'Ada'), if (!removed) ('bob', 'Bob')])
      MemberItem.of({'id': id, 'name': name, 'you': id == 'me', 'devices': <dynamic>[]}),
  ];

  @override
  Future<HeldItem?> removeMember({
    required String space,
    required String member,
    String leaving = 'space',
    String? confirmed,
  }) async {
    asked.add((leaving, confirmed));
    if (answers.isNotEmpty) return HeldItem.of(answers.removeAt(0));
    removed = true;
    return null;
  }

  @override
  Future<String?> deviceName() async => 'Laptop';
  @override
  Future<void> setLanguage(String language) async {}
  @override
  Future<List<FolderItem>> folders({required String space}) async => [];
  @override
  Future<List<DocumentItem>> documents({
    required String space,
    String words = '',
    String? folder,
    bool bin = false,
  }) async => [];
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

Widget _app(String language, Widget home) => KApp(
  onGenerateTitle: (_) => 'aktujo',
  mode: KThemeMode.system,
  localizationsDelegates: const [AppLocalizations.delegate, DocumentsLocalizations.delegate],
  supportedLocales: [Locale(language)],
  home: home,
);

/// Until what was opened or closed is there; behind a question the page goes on showing that it is busy.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _removeForGood(WidgetTester tester) async {
  final bob = find.byKey(const ValueKey('person-bob'));
  await tester.ensureVisible(bob);
  await tester.tap(find.descendant(of: bob, matching: find.byType(KIconButton)));
  await _settle(tester);
  await tester.tap(find.byKey(const ValueKey('leaving-erase')));
  await _settle(tester);
  await tester.tap(find.byKey(const ValueKey('leaving-done')));
  await _settle(tester);
}

void main() {
  for (final (language, text) in [
    ('en', 'not shown yet: 3, until 5/4/2031 at the latest. A device had the wrong clock: Phone: 3 until 5/4/2031.'),
    (
      'de',
      'sichtbare Änderungen: 3, spätestens am 4.5.2031 sind alle da. Auf einem Gerät ging die Uhr falsch: Phone: 3 bis',
    ),
  ]) {
    testWidgets('a space says what it does not show yet ($language), on a phone too', (tester) async {
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(language, DocumentsPage(archive: _Archive())));
      await _settle(tester);
      expect(find.textContaining(text), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final (language, question) in [
    ('en', 'Changes of the documents of Bob are not shown yet'),
    ('de', 'Änderungen an Dokumenten von Bob sind noch nicht sichtbar'),
  ]) {
    testWidgets('deleting the documents of a person is confirmed as it was shown ($language)', (tester) async {
      final archive = _Archive();
      await tester.pumpWidget(_app(language, SyncPage(archive: archive, space: 's')));
      await _settle(tester);
      await _removeForGood(tester);
      expect(find.textContaining(question), findsOneWidget);
      expect(find.textContaining('Phone: 1 '), findsOneWidget);

      // More came meanwhile: asked anew, with what there is now.
      await tester.tap(find.byKey(const ValueKey('confirm-action')));
      await _settle(tester);
      expect(find.textContaining('Phone: 2 '), findsOneWidget);
      expect(
        find.textContaining(language == 'de' ? 'ein Gerät ohne Namen: 1 bis' : 'a device without a name: 1 until'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('confirm-action')));
      await _settle(tester);
      expect(archive.asked, [('erase', null), ('erase', 'code-1'), ('erase', 'code-2')]);
      expect(find.byKey(const ValueKey('person-bob')), findsNothing);
    });
  }

  testWidgets('who does not confirm it leaves everything as it is', (tester) async {
    final archive = _Archive();
    await tester.pumpWidget(_app('en', SyncPage(archive: archive, space: 's')));
    await _settle(tester);
    await _removeForGood(tester);
    await tester.tap(find.text('Cancel'));
    await _settle(tester);
    expect(archive.asked, [('erase', null)]);
    expect(find.byKey(const ValueKey('person-bob')), findsOneWidget);
    expect(find.textContaining('not shown yet'), findsNothing, reason: 'the question is gone, and there is no error');
  });
}
