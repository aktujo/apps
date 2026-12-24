// SPDX-License-Identifier: MIT
//
// The app on the device, with the real Rust side: `flutter test integration_test -d macos` (or another device). Every
// test makes an archive in a temporary folder, with a key of its own in the system's key store, and removes both.
// Synchronising needs a relay, named by `--dart-define=AKTUJO_TEST_RELAY=<address>`, and its founding key,
// `AKTUJO_TEST_FOUNDING_KEY` (README.md, Development); without one those tests are skipped.
//
// The app needs a window that is drawn: on a locked screen macOS draws none, and the tests wait for ever. Without a
// window they run in Flutter's test program, with the same Rust side built for this machine (README.md, Development):
// `--dart-define=AKTUJO_LIBRARY=<the library>`. That checks the pages and the archive, not the app as it is built.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:aktujo/brand.dart';
import 'package:aktujo_documents/aktujo_documents.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart' show ExternalLibrary;
import 'package:kernoid_bridge/load.dart';
import 'package:kernoid_l10n/l10n/app_localizations.dart';
import 'package:kernoid_shell/kernoid_shell.dart';
import 'package:kernoid_ui/ui.dart';

const testRelay = String.fromEnvironment('AKTUJO_TEST_RELAY');
const testFoundingKey = String.fromEnvironment('AKTUJO_TEST_FOUNDING_KEY');
const library = String.fromEnvironment('AKTUJO_LIBRARY');

/// Pumps until [finder] finds what is expected, or fails: the Rust side answers on its own threads, which
/// `pumpAndSettle` does not wait for.
Future<void> waitFor(WidgetTester tester, Finder finder, {int seconds = 15}) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) {
      final shown = find.byType(Text).evaluate().map((e) => (e.widget as Text).data).nonNulls.join(' | ');
      fail('not shown: $finder – instead: $shown');
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pump(const Duration(milliseconds: 400));
}

/// Waits for [finder] and taps it, scrolled into view.
Future<void> tap(WidgetTester tester, Finder finder, {int seconds = 15}) async {
  await waitFor(tester, finder, seconds: seconds);
  await tester.ensureVisible(finder.first);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(finder.first);
  await tester.pump(const Duration(milliseconds: 400));
}

Finder key(String key) => find.byKey(ValueKey(key));

/// The kit's icon buttons have no text but a tooltip.
Finder icon(String tooltip) => find.byWidgetPredicate((w) => w is KIconButton && w.tooltip == tooltip);

/// The kit's own field below a key.
Future<void> enter(WidgetTester tester, String field, String text) async {
  await waitFor(tester, key(field));
  await tester.ensureVisible(key(field));
  await tester.enterText(find.descendant(of: key(field), matching: find.byType(EditableText)), text);
  await tester.pump(const Duration(milliseconds: 100));
}

/// One page in aktujo's look, in English.
Widget app(Widget home) => KApp(
  onGenerateTitle: (_) => 'aktujo',
  mode: KThemeMode.system,
  brand: aktujoBrand,
  localizationsDelegates: const [AppLocalizations.delegate, DocumentsLocalizations.delegate],
  supportedLocales: const [Locale('en')],
  home: home,
);

/// Runs [body] with an archive of its own in a temporary folder, and removes it after.
Future<void> withArchive(String name, Future<void> Function(Archive archive, Directory folder) body) async {
  final folder = await Directory.systemTemp.createTemp('aktujo-app-$name');
  final keyName = 'aktujo.test.$name';
  await KeyStore.instance.delete(key: keyName);
  final archive = await openArchive(folder: '${folder.path}/data', keyName: keyName);
  try {
    await body(archive, folder);
  } finally {
    await archive.close();
    await KeyStore.instance.delete(key: keyName);
    await folder.delete(recursive: true);
  }
}

/// A photo of a page as a PNG: light paper with dark lines of "text".
Future<void> writePage(String path) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(const Rect.fromLTWH(0, 0, 300, 400), Paint()..color = const Color(0xFFEBE6DC));
  for (var y = 30.0; y < 380; y += 24) {
    canvas.drawRect(Rect.fromLTWH(30, y, 240, 6), Paint()..color = const Color(0xFF1E1E28));
  }
  final image = await recorder.endRecording().toImage(300, 400);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  await File(path).writeAsBytes(png!.buffer.asUint8List());
}

String lease(Directory folder, [String name = 'Lease 2026.pdf']) {
  final file = File('${folder.path}/$name')..writeAsBytesSync('%PDF-1.4 $name'.codeUnits);
  return file.path;
}

/// The spaces and folders: beside the documents, or on a page of their own in a narrow window.
Future<void> showSpaces(WidgetTester tester) async {
  if (icon('Spaces and folders').evaluate().isNotEmpty) await tap(tester, icon('Spaces and folders'));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(
    () => library.isEmpty ? loadKernoid(library: 'aktujo_bridge') : loadKernoidFrom(ExternalLibrary.open(library)),
  );

  testWidgets('the app opens its archive in the shell, before anyone signs in', (tester) async {
    final folder = await Directory.systemTemp.createTemp('aktujo-app-shell');
    const keyName = 'aktujo.test.shell';
    await KeyStore.instance.delete(key: keyName);
    late Archive archive;
    await tester.pumpWidget(
      KernoidApp(
        brand: aktujoBrand,
        offersLogin: false,
        features: [
          DocumentsFeature(
            open: () async => archive = await openArchive(folder: folder.path, keyName: keyName),
          ),
        ],
      ),
    );
    // In the system's language: found by key and kind, not by its words.
    await waitFor(tester, key('nav-documents'));
    await waitFor(tester, find.byType(DocumentsPage));
    expect(await KeyStore.instance.read(key: keyName), isNotNull);
    // No login in the bars: the settings of this device stand in its place.
    expect(key('nav-account'), findsNothing);
    expect(find.byIcon(KIcons.logIn), findsNothing);
    expect(find.byIcon(KIcons.sunMoon), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await archive.close();
    await KeyStore.instance.delete(key: keyName);
    await folder.delete(recursive: true);
  });

  testWidgets('a space is founded, a file added, found, filed and put into the bin', (tester) async {
    await withArchive('found', (archive, folder) async {
      final file = lease(folder);
      await tester.pumpWidget(app(DocumentsPage(archive: archive, pickFiles: () async => [file])));
      await tap(tester, find.text('New space'));
      await enter(tester, 'ask-text', 'Home');
      await tap(tester, key('ask-confirm'));
      await tap(tester, find.text('Add files'));
      await waitFor(tester, find.text('1 added'));
      await waitFor(tester, find.text('Lease 2026'));

      await enter(tester, 'search', 'nothing like it');
      await waitFor(tester, find.text('Nothing found'));
      // More words than the search takes: said so, and gone with the next search.
      await enter(tester, 'search', 'word ' * 100);
      await waitFor(tester, find.text('Too many words to search for at once.'));
      await enter(tester, 'search', '(lease');
      await waitFor(tester, find.text('Lease 2026'));
      expect(find.text('Too many words to search for at once.'), findsNothing);
      await enter(tester, 'search', '');

      await tap(tester, find.text('Lease 2026'));
      await waitFor(tester, find.text('Lease 2026.pdf'));
      await enter(tester, 'file-into', 'Flat');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await waitFor(tester, find.widgetWithText(KChip, 'Flat'));
      await tap(tester, icon('Into the bin'));
      await waitFor(tester, icon('Out of the bin'));
      await tap(tester, icon('Out of the bin'));
      await waitFor(tester, icon('Into the bin'));
      await tap(tester, key('back'));

      // The folder shows what is in it, and is renamed and removed; the document stays.
      final space = (await archive.spaces()).single.id;
      final flat = (await archive.folders(space: space)).single.id;
      await showSpaces(tester);
      await tap(tester, key('folder-$flat'));
      await waitFor(tester, find.text('Home / Flat'));
      await waitFor(tester, find.text('Lease 2026'));
      await showSpaces(tester);
      await tester.longPress(key('folder-$flat'));
      await tap(tester, find.text('Rename folder'));
      await enter(tester, 'ask-text', 'House');
      await tap(tester, key('ask-confirm'));
      await waitFor(tester, find.textContaining('House'));
      await tester.longPress(key('folder-$flat'));
      await tap(tester, find.text('Remove folder'));
      await tap(tester, key('confirm-action'));
      if (key('back').evaluate().isNotEmpty) await tap(tester, key('back'));
      await waitFor(tester, find.text('Lease 2026'));
      expect(await archive.folders(space: space), isEmpty);

      await tap(tester, find.text('Lease 2026'));
      await tap(tester, icon('Into the bin'));
      await waitFor(tester, icon('Out of the bin'));
      await tap(tester, key('back'));
      await waitFor(tester, find.text('No documents yet. Add PDFs or images.'));
      await tap(tester, icon('Bin'));
      await waitFor(tester, find.text('Lease 2026'));

      // Opened again with the kept key: the same archive.
      await tester.pumpWidget(const SizedBox());
      await archive.close();
      final again = await openArchive(folder: '${folder.path}/data', keyName: 'aktujo.test.found');
      expect((await again.spaces()).single.trashed, 1);
    });
  });

  testWidgets('sync is offered, and a relay that does not answer or a wrong invitation is said so', (tester) async {
    await withArchive('sync', (archive, folder) async {
      await archive.foundSpace(name: 'Home');
      await tester.pumpWidget(app(DocumentsPage(archive: archive)));
      await tap(tester, icon('Sync and sharing'));
      // Port 9 (discard) of this machine: nothing answers there.
      await enter(tester, 'relay', 'http://127.0.0.1:9/relay/aktujo');
      await enter(tester, 'device-name', 'Test');
      await tap(tester, find.text('Start syncing'));
      await waitFor(tester, find.textContaining('Something went wrong'), seconds: 40);
      expect(find.text('Start syncing'), findsOneWidget, reason: 'not synced after a failure');
      await tap(tester, key('back'));

      await showSpaces(tester);
      await tap(tester, find.text('Join a space'));
      await enter(tester, 'invitation', 'not an invitation');
      await tap(tester, key('join'));
      await waitFor(tester, find.textContaining('Something went wrong'));
      expect((await archive.spaces()).length, 1);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('a space is synced through a real relay and shared, and a person removed again', (tester) async {
    late String invitation;
    late String space;
    final guest = await Directory.systemTemp.createTemp('aktujo-app-guest');
    const guestKey = 'aktujo.test.guest';
    await KeyStore.instance.delete(key: guestKey);
    await withArchive('relay', (archive, folder) async {
      space = await archive.foundSpace(name: 'Shared');
      await archive.addFiles(space: space, paths: [lease(folder)]);
      await tester.pumpWidget(app(DocumentsPage(archive: archive)));
      await tap(tester, icon('Sync and sharing'));
      await enter(tester, 'relay', testRelay);
      await enter(tester, 'device-name', 'Laptop');
      // The relay asks for its founding key: without it the page says so, and nothing is synced.
      await tap(tester, find.text('Start syncing'));
      await waitFor(tester, find.textContaining('Something went wrong'), seconds: 40);
      expect((await archive.spaces()).single.relay, isNull);
      expect(
        tester.widget<KTextField>(key('founding-key')).obscureText,
        isTrue,
        reason: 'a key is not shown while it is typed',
      );
      await enter(tester, 'founding-key', testFoundingKey);
      await tap(tester, find.text('Start syncing'));
      await waitFor(tester, key('secret'), seconds: 40);
      expect(find.text('Recovery code'), findsOneWidget);
      await tap(tester, key('secret-done'));
      await waitFor(tester, find.text(testRelay));
      await waitFor(tester, find.textContaining('this device'));

      // Another person, who may only read.
      await tap(tester, find.text('Another person'));
      await tap(tester, key('may-write'));
      await tap(tester, key('invite'));
      await waitFor(tester, key('secret'), seconds: 40);
      invitation = tester.widget<Text>(find.descendant(of: key('secret'), matching: find.byType(Text))).data!;
      expect(invitation, contains('#streams='));
      await tap(tester, key('secret-done'));
      await tester.pumpWidget(const SizedBox());

      // Asked where nothing answers: the request is kept, and the page says why it waits.
      final nowhere = invitation.replaceFirst(RegExp(r':\d+/'), ':1/');
      expect(nowhere, isNot(invitation));
      await withArchive('tablet', (tablet, _) async {
        await tester.pumpWidget(app(DocumentsPage(archive: tablet)));
        await tap(tester, find.text('Join a space'));
        await enter(tester, 'invitation', nowhere);
        await tap(tester, key('join'));
        await waitFor(tester, find.text('Waiting to be added by a device that manages this space.'), seconds: 40);
        final kept = (await tablet.spaces()).single;
        expect(kept.waiting, isTrue);
        expect(find.text(kept.syncProblem!), findsOneWidget);
        expect(find.text('Add files'), findsNothing);
        await tester.pumpWidget(const SizedBox());
      });

      // The native library holds one archive: the guest asks to join, the first device takes them in, the guest reads.
      var there = await openArchive(folder: '${guest.path}/data', keyName: guestKey);
      expect(await there.join(invitation: invitation, name: 'Tablet'), space);
      final here = await openArchive(folder: '${folder.path}/data', keyName: 'aktujo.test.relay');
      // Opening it already synchronises in the background: whichever was first added the guest.
      await here.syncNow(space: space);
      expect((await here.members(space: space)).where((m) => !m.you), hasLength(1));
      there = await openArchive(folder: '${guest.path}/data', keyName: guestKey);
      await there.syncNow(space: space);
      final joined = (await there.spaces()).single;
      expect(joined.name, 'Shared');
      expect(joined.documents, 1);
      expect(joined.permissions, isEmpty);

      // Removed again; what is theirs stays with the space.
      final back = await openArchive(folder: '${folder.path}/data', keyName: 'aktujo.test.relay');
      final person = (await back.members(space: space)).singleWhere((m) => !m.you);
      await tester.pumpWidget(app(DocumentsPage(archive: back)));
      await tap(tester, icon('Sync and sharing'));
      final row = key('person-${person.id}');
      await waitFor(tester, row);
      await tap(tester, find.descendant(of: row, matching: find.byType(KIconButton)));
      await waitFor(tester, key('leaving-erase'));
      await tap(tester, key('leaving-done'));
      final end = DateTime.now().add(const Duration(seconds: 40));
      while (row.evaluate().isNotEmpty && DateTime.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect((await back.members(space: space)).length, 1);
      await tap(tester, find.text('Sync now'));
      await waitFor(tester, find.textContaining('received'), seconds: 40);
      await tester.pumpWidget(const SizedBox());
    });
    await KeyStore.instance.delete(key: guestKey);
    await guest.delete(recursive: true);
  }, skip: testRelay.isEmpty);

  testWidgets('kinds are made and imported, and a document gets a kind and values', (tester) async {
    await withArchive('kinds', (archive, folder) async {
      final space = await archive.foundSpace(name: 'Home');
      await archive.addFiles(space: space, paths: [lease(folder, 'Lease.pdf')]);
      final kinds = File('${folder.path}/kinds.json')
        ..writeAsStringSync(
          '{"author": "test", "name": "Receipts", "kinds": [{"id": "receipt", "name": "Receipt", "fields": []}]}',
        );
      await tester.pumpWidget(app(KindsPage(archive: archive, space: space, pickFile: () async => kinds.path)));
      await waitFor(tester, find.text('No kinds yet. Add one, or take a template from a catalog.'));
      await tap(tester, find.text('Add a kind'));
      await enter(tester, 'ask-text', 'Contract');
      await tap(tester, key('ask-confirm'));
      await tap(tester, find.text('Contract'));
      await tap(tester, find.text('Add a field'));
      await enter(tester, 'field-name', 'Deposit');
      await tap(tester, find.descendant(of: key('field-type'), matching: find.text('text')));
      await tap(tester, key('option-money'));
      await tap(tester, key('field-done'));
      await waitFor(tester, find.text('deposit · amount'));
      await tap(tester, find.text('Add a word'));
      await enter(tester, 'word', 'lease');
      await tap(tester, key('word-done'));
      await waitFor(tester, find.text('lease 6'));
      await tap(tester, icon('Import a file of kinds'));
      await waitFor(tester, find.text('1 kinds changed'));
      expect(find.text('Receipt'), findsOneWidget);
      // A template tells where the kind came from; a kind made here has none.
      expect(find.text('From a template imported as a file'), findsOneWidget);

      // The document: its kind chosen, a value typed.
      final document = (await archive.documents(space: space)).single.id;
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app(DocumentsPage(archive: archive)));
      await tap(tester, find.text('Lease'));
      await tap(tester, find.text('No kind'));
      await tap(tester, key('option-contract'));
      await tap(tester, key('field-deposit'));
      await enter(tester, 'ask-line', '1200,50 eur');
      await tap(tester, key('ask-done'));
      await waitFor(tester, find.text('1200.50 EUR'));
      expect((await archive.document(space: space, document: document)).kindId, 'contract');
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('pages are scanned into one PDF, shown as they will be', (tester) async {
    await withArchive('scan', (archive, folder) async {
      final space = await archive.foundSpace(name: 'Home');
      final pages = ['${folder.path}/page 1.png', '${folder.path}/page 2.png'];
      await tester.runAsync(() async {
        for (final page in pages) {
          await writePage(page);
        }
      });
      String? saved;
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => Center(
              child: KButton(
                label: 'Start',
                onPressed: () async => saved = await Navigator.of(context).push<String>(
                  KPageRoute(
                    builder: (_) => ScanPage(archive: archive, space: space, pickImages: () async => pages),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tap(tester, find.text('Start'));
      await waitFor(tester, find.text('No pages yet.'));
      if (Platform.isMacOS || Platform.isLinux || Platform.isWindows) {
        expect(find.text('Take a photo'), findsNothing, reason: 'a computer chooses images');
      }
      await tap(tester, find.text('Grey'));
      await tap(tester, find.text('Choose images'));
      await waitFor(tester, find.byType(Image), seconds: 60);
      await tap(tester, icon('Turn'));
      // The corners of the sheet, moved by hand: the top left a little inwards.
      await tap(tester, icon('Corners'));
      await waitFor(tester, key('corner-0'), seconds: 60);
      await tester.drag(key('corner-0'), const Offset(40, 30));
      await tester.pump();
      await tap(tester, key('corners-done'));
      await waitFor(tester, find.byType(Image), seconds: 60);
      await enter(tester, 'scan-title', 'Letter');
      await tap(tester, key('scan-save'));
      final end = DateTime.now().add(const Duration(seconds: 60));
      while (saved == null && DateTime.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(saved, isNotNull);
      final detail = await archive.document(space: space, document: saved!);
      expect(detail.item.title, 'Letter');
      expect(detail.versions.single.mediaType, 'application/pdf');
      final pdf = await archive.original(space: space, document: saved!, number: 1);
      expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('a space is exported as a ZIP and read back in as a new one', (tester) async {
    await withArchive('export', (archive, folder) async {
      final space = await archive.foundSpace(name: 'Home');
      await archive.addFiles(space: space, paths: [lease(folder, 'Lease.pdf')]);
      String? zip;
      await tester.pumpWidget(
        app(
          DocumentsPage(
            archive: archive,
            saveTo: (suggested) async => zip = '${folder.path}/$suggested',
            pickZip: () async => zip,
          ),
        ),
      );
      await waitFor(tester, find.text('Lease'));
      await tap(tester, icon('More'));
      await tap(tester, find.text('Export'));
      await waitFor(tester, find.textContaining('not encrypted'));
      await tap(tester, key('confirm-action'));
      await waitFor(tester, find.text('Exported: 1 documents.'));
      expect(File(zip!).existsSync(), isTrue);
      expect(zip, endsWith('.zip'));

      await showSpaces(tester);
      await tap(tester, find.text('Read an export back in'));
      await enter(tester, 'ask-line', 'Home again');
      await tap(tester, key('ask-done'));
      await waitFor(tester, find.textContaining('Read in: 1 documents'));
      expect((await archive.spaces()).map((s) => s.name), containsAll(['Home', 'Home again']));
      await tester.pumpWidget(const SizedBox());
    });
  });
}
