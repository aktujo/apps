// SPDX-License-Identifier: MIT
import 'dart:async';

import 'package:kernoid_l10n/l10n/app_localizations.dart';
import 'package:kernoid_shell/app/format.dart';
import 'package:kernoid_shell/widgets/states.dart';
import 'package:kernoid_ui/ui.dart';

import '../archive.dart';
import '../l10n/documents_localizations.dart';
import '../ui/dialogs.dart';
import '../ui/parts.dart';
import '../viewing.dart';

/// A document: its title, folders, kind, fields, versions and the text read from it; into the bin and out again.
class DocumentPage extends StatefulWidget {
  const DocumentPage({super.key, required this.archive, required this.space, required this.document});

  final Archive archive;
  final String space;
  final String document;

  @override
  State<DocumentPage> createState() => _DocumentPageState();
}

class _DocumentPageState extends State<DocumentPage> {
  DocumentDetail? _detail;
  List<KindItem> _kinds = [];
  Object? _failure;
  final _folder = TextEditingController();
  Timer? _refresh;

  Archive get _archive => widget.archive;

  @override
  void initState() {
    super.initState();
    _run(() async {});
    // What is read in the background shows as it is done.
    _refresh = Timer.periodic(const Duration(seconds: 2), (_) {
      if (const {'waiting', 'reading'}.contains(_detail?.item.reading)) _run(() async {});
    });
  }

  @override
  void dispose() {
    _refresh?.cancel();
    _folder.dispose();
    super.dispose();
  }

  /// Does something and shows the document as it is after it.
  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
      final detail = await _archive.document(space: widget.space, document: widget.document);
      final kinds = await _archive.kinds(space: widget.space);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _kinds = kinds;
        _failure = null;
      });
    } catch (error) {
      if (mounted) setState(() => _failure = error);
    }
  }

  Future<void> _editField(FieldItem field) async {
    final l = DocumentsLocalizations.of(context);
    final text = await askLine(
      context,
      title: field.name,
      label: typeLabel(l, field.fieldType),
      initial: field.value.isEmpty ? (field.suggested ?? '') : field.value,
      hint: typeHint(l, field.fieldType),
      action: AppLocalizations.of(context).save,
    );
    if (text == null) return;
    await _run(() => _archive.setField(space: widget.space, document: widget.document, key: field.key, text: text));
  }

  Future<void> _rename(String title) async {
    final l = DocumentsLocalizations.of(context);
    final text = await askText(context, title: l.docTitle, initial: title, confirm: AppLocalizations.of(context).save);
    if (text == null) return;
    await _run(() => _archive.setTitle(space: widget.space, document: widget.document, title: text));
  }

  void _file(String folder) {
    _folder.clear();
    if (folder.trim().isEmpty) return;
    _run(() => _archive.file(space: widget.space, document: widget.document, folder: folder.trim()));
  }

  String _kindName(String id) => _kinds.where((k) => k.id == id).map((k) => k.name).firstOrNull ?? id;

  @override
  Widget build(BuildContext context) {
    final l = DocumentsLocalizations.of(context);
    final detail = _detail;
    if (detail == null) {
      return KScaffold(
        topBar: const KTopBar(),
        body: _failure == null ? const KLoading() : ErrorView(error: _failure!, onRetry: () => _run(() async {})),
      );
    }
    final item = detail.item;
    return KScaffold(
      topBar: KTopBar(
        title: item.title,
        actions: [
          KIconButton(icon: KIcons.pencil, tooltip: l.docTitle, onPressed: () => _rename(item.title)),
          KIconButton(
            icon: item.trashed ? KIcons.undo2 : KIcons.trash2,
            tooltip: item.trashed ? l.fromBin : l.toBin,
            onPressed: () =>
                _run(() => _archive.setTrashed(space: widget.space, document: widget.document, trashed: !item.trashed)),
          ),
        ],
      ),
      body: PageList(
        children: [
          Muted([item.date, ?item.kind].join(' · ')),
          if (_failure != null) Problem(failureText(AppLocalizations.of(context), _failure!)),
          const SizedBox(height: 12),
          KSection(
            title: l.docFolders,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (item.folders.isNotEmpty) ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final folder in item.folders)
                        KChip(
                          label: folder.name,
                          icon: KIcons.folder,
                          tooltip: l.docUnfile(folder.name),
                          onDeleted: () => _run(
                            () => _archive.unfile(space: widget.space, document: widget.document, folder: folder.id),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                KTextField(
                  key: const ValueKey('file-into'),
                  controller: _folder,
                  icon: KIcons.folderPlus,
                  hint: l.docFileInto,
                  onSubmitted: _file,
                ),
              ],
            ),
          ),
          KSection(
            title: l.docKind,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KSelect<String>(
                  key: const ValueKey('kind'),
                  // The menu gives nothing back for a choice without a value: no kind is the empty one.
                  value: _kinds.any((k) => k.id == detail.kindId) ? detail.kindId : '',
                  options: [('', l.docNoKind), for (final kind in _kinds) (kind.id, kind.name)],
                  onChanged: (kind) => _run(
                    () => _archive.setKind(
                      space: widget.space,
                      document: widget.document,
                      kind: kind.isEmpty ? null : kind,
                    ),
                  ),
                ),
                if (detail.kindSuggested != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Muted(l.suggestedKind(_kindName(detail.kindSuggested!))),
                  ),
                if (detail.kindSuggested != null || detail.fields.any((f) => f.suggested != null))
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: KButton(
                        label: l.confirmSuggestions,
                        icon: KIcons.check,
                        onPressed: () =>
                            _run(() => _archive.confirmSuggestions(space: widget.space, document: widget.document)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (detail.fields.isNotEmpty)
            KSection(
              title: l.docFields,
              child: Column(
                children: [
                  for (final field in detail.fields)
                    KListRow(
                      key: ValueKey('field-${field.key}'),
                      dense: true,
                      title: Text(field.name),
                      subtitle: Text(
                        [
                          field.value.isEmpty ? l.noValue : field.value,
                          if (field.suggested != null) '${field.suggested} (${l.docSuggested})',
                        ].join(' · '),
                      ),
                      trailing: Icon(KIcons.pencil, size: 15, color: context.k.muted),
                      onTap: () => _editField(field),
                    ),
                ],
              ),
            ),
          KSection(
            title: l.docVersions,
            child: Column(
              children: [
                for (final version in detail.versions)
                  KListRow(
                    key: ValueKey('version-${version.number}'),
                    dense: true,
                    leading: Muted('v${version.number}'),
                    title: Text(version.name),
                    subtitle: Text('${version.mediaType} · ${bytes(version.size)}'),
                    trailing: Icon(KIcons.eye, size: 15, color: context.k.muted),
                    onTap: () => viewVersion(
                      context,
                      _archive,
                      space: widget.space,
                      document: widget.document,
                      version: version,
                    ),
                  ),
              ],
            ),
          ),
          KSection(
            title: l.text,
            child: detail.text.isEmpty && const {'failed', 'skipped'}.contains(item.reading)
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (item.reading == 'failed')
                        Problem(l.failedHint)
                      else
                        Text(l.skippedHint, style: KText.body(context.k)),
                      const SizedBox(height: 12),
                      KButton(
                        key: const ValueKey('read-again'),
                        label: l.readingAgain,
                        icon: KIcons.refreshCw,
                        onPressed: () => _run(() => _archive.readAgain(space: widget.space, document: widget.document)),
                      ),
                    ],
                  )
                : KSelectable.text(
                    detail.text.isNotEmpty
                        ? detail.text
                        : switch (item.reading) {
                            'waiting' => l.readingWaiting,
                            'reading' => l.readingReading,
                            _ => l.noText,
                          },
                    style: KText.body(context.k).copyWith(fontSize: 14),
                  ),
          ),
        ],
      ),
    );
  }
}
