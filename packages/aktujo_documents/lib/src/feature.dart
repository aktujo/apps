// SPDX-License-Identifier: MIT
import 'package:kernoid_bridge/kernoid_bridge.dart';
import 'package:kernoid_l10n/l10n/app_localizations.dart';
import 'package:kernoid_shell/kernoid_shell.dart';
import 'package:kernoid_ui/ui.dart';

import 'archive.dart';
import 'l10n/documents_localizations.dart';
import 'opening.dart';
import 'pages/documents_page.dart';

/// aktujo's archive in an app on kernoid's shell: on the device, before anyone signs in, and just the same after.
class DocumentsFeature extends KFeature {
  /// [open] opens the archive – the app's own, or another for a test.
  DocumentsFeature({Future<Archive> Function() open = openArchive}) : _opening = open;

  final Future<Archive> Function() _opening;

  /// The archive, opened once for the app: by the first who asks, and again after a failure.
  Future<Archive>? _archive;

  Future<Archive> _open() => _archive ??= _opening();

  Future<Archive> _openAgain() {
    _archive = null;
    return _open();
  }

  @override
  String get id => 'documents';

  @override
  IconData get icon => KIcons.archive;

  @override
  String label(AppLocalizations l) => lookupDocumentsLocalizations(Locale(l.localeName)).documents;

  @override
  bool offeredBy(Kernoid account) => true;

  @override
  bool get onDevice => true;

  @override
  KFeatureSession startOnDevice(BuildContext context) => _start();

  @override
  KFeatureSession start(BuildContext context, Kernoid account) => _start();

  /// Opens the archive with the app, whatever page is shown: it reads and synchronises in the background from then on.
  KFeatureSession _start() {
    _open().ignore();
    return KFeatureSession();
  }

  @override
  Widget pageOnDevice() => _Opening(this);

  @override
  Widget page(Kernoid account) => _Opening(this);

  @override
  List<LocalizationsDelegate<dynamic>> get localizationsDelegates => const [DocumentsLocalizations.delegate];
}

/// The documents once the archive is open – or why it is not.
class _Opening extends StatefulWidget {
  const _Opening(this.feature);

  final DocumentsFeature feature;

  @override
  State<_Opening> createState() => _OpeningState();
}

class _OpeningState extends State<_Opening> {
  late Future<Archive> _archive = widget.feature._open();

  @override
  Widget build(BuildContext context) {
    final l = DocumentsLocalizations.of(context);
    return FutureBuilder(
      future: _archive,
      builder: (context, opened) {
        if (opened.hasData) return DocumentsPage(archive: opened.data!);
        if (!opened.hasError || opened.connectionState != ConnectionState.done) {
          return const KScaffold(body: KLoading());
        }
        return KScaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l.error(problemOf(opened.error!)), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  KButton(label: l.tryAgain, onPressed: () => setState(() => _archive = widget.feature._openAgain())),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
