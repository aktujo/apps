// SPDX-License-Identifier: MIT
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:kernoid_l10n/l10n/app_localizations.dart';
import 'package:kernoid_ui/ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'archive.dart';
import 'l10n/documents_localizations.dart';
import 'ui/dialogs.dart';

/// Phones and tablets hand an export to the system's share sheet (Files, a drive, mail); computers save it where the
/// person says.
bool get _phone => Platform.isIOS || Platform.isAndroid;

/// Exports a space as a ZIP, after saying it is not encrypted, and says what came of it.
/// [saveTo] chooses where on a computer – the system's dialog, or a path given by a test.
Future<void> exportSpace(
  BuildContext context,
  Archive archive,
  String space, {
  Future<String?> Function(String suggested)? saveTo,
}) async {
  final l = DocumentsLocalizations.of(context);
  if (!await confirmAction(context, text: l.spaceExportHint, confirm: l.spaceExport)) return;
  final name = await archive.exportFileName(space: space);
  if (_phone) {
    // An iPad shows its share sheet beside something.
    final box = context.mounted ? context.findRenderObject() as RenderBox? : null;
    final origin = box == null || !box.hasSize ? null : box.localToGlobal(Offset.zero) & box.size;
    // A folder of its own, taken away again: the ZIP is not encrypted.
    final folder = await (await getTemporaryDirectory()).createTemp('aktujo-export');
    final ExportItem exported;
    try {
      final path = '${folder.path}${Platform.pathSeparator}$name';
      exported = await archive.exportSpace(space: space, path: path);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(path, mimeType: 'application/zip')],
          sharePositionOrigin: origin,
        ),
      );
    } finally {
      await folder.delete(recursive: true);
    }
    if (context.mounted) await _tellExport(context, exported);
    return;
  }
  final path = await (saveTo ?? (suggested) async => (await getSaveLocation(suggestedName: suggested))?.path)(name);
  if (path == null) return;
  final exported = await archive.exportSpace(space: space, path: path);
  if (context.mounted) await _tellExport(context, exported);
}

Future<void> _tellExport(BuildContext context, ExportItem exported) {
  final l = DocumentsLocalizations.of(context);
  return _tell(context, l.exported(exported.documents), [
    if (exported.missing > 0) l.exportedMissing(exported.missing),
  ]);
}

/// Says that something is done – and what is missing, if anything is, in a note that stays until it is closed.
Future<void> _tell(BuildContext context, String done, List<String> missing) async {
  if (missing.isEmpty) return KToast.show(context, done);
  await showNote(context, text: [done, ...missing].join(' '), close: AppLocalizations.of(context).close);
}

/// Reads an export back in as a new space; says what came of it and returns its identity, none if cancelled.
/// [pickZip] chooses the file – the system's dialog, or a path given by a test.
Future<String?> importSpace(BuildContext context, Archive archive, {Future<String?> Function()? pickZip}) async {
  final l = DocumentsLocalizations.of(context);
  const group = XTypeGroup(
    label: 'ZIP',
    extensions: ['zip'],
    mimeTypes: ['application/zip'],
    uniformTypeIdentifiers: ['public.zip-archive'],
  );
  final path = await (pickZip ?? () async => (await openFile(acceptedTypeGroups: [group]))?.path)();
  if (path == null || !context.mounted) return null;
  final name = await askLine(context, title: l.importTitle, label: l.importName, action: l.importStart);
  if (name == null) return null;
  final imported = await archive.importSpace(path: path, name: name);
  if (context.mounted) {
    await _tell(context, l.importDone(imported.documents, imported.kinds), [
      if (imported.missing > 0) l.importMissing(imported.missing),
      if (imported.skipped.isNotEmpty) l.importSkipped(imported.skipped.join('; ')),
    ]);
  }
  return imported.space;
}
