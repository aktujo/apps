// SPDX-License-Identifier: MIT
import 'package:file_selector/file_selector.dart';
import 'package:kernoid_l10n/l10n/app_localizations.dart';
import 'package:kernoid_shell/app/format.dart';
import 'package:kernoid_shell/widgets/states.dart';
import 'package:kernoid_ui/ui.dart';

import '../archive.dart';
import '../l10n/documents_localizations.dart';
import '../ui/dialogs.dart';
import '../ui/parts.dart';
import 'catalog_page.dart';

/// The kinds of a space: added, renamed, removed; their fields and words; a file of kinds imported, or a template
/// taken from a catalog.
class KindsPage extends StatefulWidget {
  const KindsPage({super.key, required this.archive, required this.space, this.pickFile});

  final Archive archive;
  final String space;

  /// How a file of kinds is chosen – the system's dialog, or a path given by a test.
  final Future<String?> Function()? pickFile;

  @override
  State<KindsPage> createState() => _KindsPageState();
}

class _KindsPageState extends State<KindsPage> {
  List<KindItem>? _kinds;

  /// The kinds shown with their fields and words.
  final _open = <String>{};
  String? _problem;

  Archive get _archive => widget.archive;

  @override
  void initState() {
    super.initState();
    _run(() async {});
  }

  /// Does something and shows the kinds as they are after it.
  Future<void> _run(Future<void> Function() action) async {
    Object? problem;
    try {
      await action();
    } catch (error) {
      problem = error;
    }
    List<KindItem>? kinds;
    try {
      kinds = await _archive.kinds(space: widget.space);
    } catch (error) {
      problem ??= error;
    }
    if (!mounted) return;
    setState(() {
      _kinds = kinds ?? _kinds ?? const [];
      _problem = problem == null ? null : failureText(AppLocalizations.of(context), problem);
    });
  }

  Future<void> _addKind() async {
    final l = DocumentsLocalizations.of(context);
    final name = await askText(context, title: l.addKind, label: l.kindName, confirm: l.addKind);
    if (name == null) return;
    await _run(() => _archive.addKind(space: widget.space, name: name));
  }

  Future<void> _rename(KindItem kind) async {
    final l = DocumentsLocalizations.of(context);
    final kit = AppLocalizations.of(context);
    final name = await askText(context, title: kit.rename, label: l.kindName, initial: kind.name, confirm: kit.save);
    if (name == null) return;
    await _run(() => _archive.renameKind(space: widget.space, kind: kind.id, name: name));
  }

  Future<void> _remove(KindItem kind) async {
    final l = DocumentsLocalizations.of(context);
    final kit = AppLocalizations.of(context);
    if (!await confirmAction(context, text: l.removeKindConfirm(kind.name), confirm: kit.remove, danger: true)) return;
    await _run(() => _archive.removeKind(space: widget.space, kind: kind.id));
  }

  Future<void> _addField(KindItem kind) async {
    final field = await showKDialog<(String, String)>(context, builder: (_) => const _NewField());
    if (field == null) return;
    await _run(() => _archive.addField(space: widget.space, kind: kind.id, name: field.$1, fieldType: field.$2));
  }

  Future<void> _addWord(KindItem kind) async {
    final word = await showKDialog<(String, int)>(context, builder: (_) => const _NewWord());
    if (word == null) return;
    await _run(() => _archive.setWord(space: widget.space, kind: kind.id, word: word.$1, weight: word.$2));
  }

  Future<String?> _pickJson() async {
    const group = XTypeGroup(
      label: 'JSON',
      extensions: ['json'],
      mimeTypes: ['application/json'],
      uniformTypeIdentifiers: ['public.json'],
    );
    return (await openFile(acceptedTypeGroups: [group]))?.path;
  }

  Future<void> _import() async {
    final path = await (widget.pickFile ?? _pickJson)();
    if (path == null) return;
    await _run(() async {
      final changed = await _archive.importKinds(space: widget.space, path: path);
      if (mounted) KToast.show(context, DocumentsLocalizations.of(context).imported(changed));
    });
  }

  Future<void> _catalog() async {
    await Navigator.of(context).push<void>(
      KPageRoute(
        builder: (_) => CatalogPage(archive: _archive, space: widget.space),
      ),
    );
    await _run(() async {});
  }

  /// Where a kind came from: the template and the source of its catalog, or a file; and whether it was changed here
  /// since.
  String _origin(DocumentsLocalizations l, KindOrigin origin) {
    final (template, source) = (origin.template, origin.source);
    final from = template != null && source != null ? l.kindFromTemplate(template, source) : l.kindFromFile;
    return origin.changed ? '$from · ${l.kindChangedHere}' : from;
  }

  @override
  Widget build(BuildContext context) {
    final l = DocumentsLocalizations.of(context);
    final kinds = _kinds;
    return KScaffold(
      topBar: KTopBar(
        title: l.kindsTitle,
        actions: [
          KIconButton(icon: KIcons.globe, tooltip: l.catalog, onPressed: _catalog),
          KIconButton(icon: KIcons.upload, tooltip: l.importKinds, onPressed: _import),
        ],
      ),
      body: kinds == null
          ? const KLoading()
          : PageList(
              children: [
                Muted(l.kindsIntro),
                if (_problem != null) Problem(_problem!),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: KButton(label: l.addKind, icon: KIcons.plus, tone: KTone.primary, onPressed: _addKind),
                ),
                if (kinds.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: EmptyView(l.noKinds, icon: KIcons.listChecks),
                  ),
                for (final kind in kinds) _kind(l, kind),
              ],
            ),
    );
  }

  Widget _kind(DocumentsLocalizations l, KindItem kind) {
    final kit = AppLocalizations.of(context);
    final k = context.k;
    final open = _open.contains(kind.id);
    return KCard(
      key: ValueKey('kind-${kind.id}'),
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            expanded: open,
            child: KListRow(
              title: Text(kind.name),
              subtitle: Text(
                [
                  if (kind.fields.isNotEmpty) kind.fields.map((f) => f.name).join(', '),
                  if (kind.origin != null) _origin(l, kind.origin!),
                ].join('\n'),
              ),
              trailing: Icon(open ? KIcons.chevronDown : KIcons.chevronRight, size: 16, color: k.muted),
              onTap: () => setState(() => open ? _open.remove(kind.id) : _open.add(kind.id)),
            ),
          ),
          if (open) ...[
            const KDivider(),
            for (final field in kind.fields)
              KListRow(
                dense: true,
                title: Text(field.name),
                subtitle: Text('${field.key} · ${typeLabel(l, field.fieldType)}'),
                trailing: KIconButton(
                  icon: KIcons.x,
                  tooltip: l.kindsRemoveField(field.name),
                  onPressed: () => _run(() => _archive.removeField(space: widget.space, kind: kind.id, key: field.key)),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (kind.words.isNotEmpty) ...[
                    Muted(l.words),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final word in kind.words)
                          KChip(
                            label: '${word.word} ${word.weight}',
                            tooltip: kit.remove,
                            onDeleted: () => _run(
                              () => _archive.setWord(space: widget.space, kind: kind.id, word: word.word, weight: 0),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      KButton(label: l.addField, onPressed: () => _addField(kind)),
                      KButton(label: l.addWord, onPressed: () => _addWord(kind)),
                      KButton(label: kit.rename, onPressed: () => _rename(kind)),
                      KButton(label: kit.remove, tone: KTone.danger, onPressed: () => _remove(kind)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Asks for the name and the type of a new field.
class _NewField extends StatefulWidget {
  const _NewField();

  @override
  State<_NewField> createState() => _NewFieldState();
}

class _NewFieldState extends State<_NewField> {
  final _name = TextEditingController();
  String _type = 'text';

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() {
    final name = _name.text.trim();
    if (name.isNotEmpty) Navigator.of(context).pop((name, _type));
  }

  @override
  Widget build(BuildContext context) {
    final l = DocumentsLocalizations.of(context);
    return KDialog(
      title: l.addField,
      width: 400,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KTextField(
            key: const ValueKey('field-name'),
            controller: _name,
            autofocus: true,
            label: l.fieldName,
            onSubmitted: (_) => _done(),
          ),
          const SizedBox(height: 12),
          KSelect<String>(
            key: const ValueKey('field-type'),
            label: l.kindsFieldType,
            value: _type,
            options: [
              for (final type in ['text', 'date', 'money', 'number', 'flag']) (type, typeLabel(l, type)),
            ],
            onChanged: (type) => setState(() => _type = type),
          ),
        ],
      ),
      actions: [
        KButton(
          label: AppLocalizations.of(context).cancel,
          tone: KTone.quiet,
          onPressed: () => Navigator.of(context).pop(),
        ),
        KButton(key: const ValueKey('field-done'), label: l.addField, tone: KTone.primary, onPressed: _done),
      ],
    );
  }
}

/// Asks for a word that speaks for a kind, and its weight.
class _NewWord extends StatefulWidget {
  const _NewWord();

  @override
  State<_NewWord> createState() => _NewWordState();
}

class _NewWordState extends State<_NewWord> {
  final _word = TextEditingController();
  final _weight = TextEditingController(text: '6');

  @override
  void dispose() {
    _word.dispose();
    _weight.dispose();
    super.dispose();
  }

  void _done() {
    final word = _word.text.trim();
    if (word.isNotEmpty) Navigator.of(context).pop((word, int.tryParse(_weight.text.trim()) ?? 1));
  }

  @override
  Widget build(BuildContext context) {
    final l = DocumentsLocalizations.of(context);
    return KDialog(
      title: l.addWord,
      width: 400,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Muted(l.wordsHint),
          const SizedBox(height: 12),
          KTextField(key: const ValueKey('word'), controller: _word, autofocus: true, label: l.word),
          const SizedBox(height: 12),
          KTextField(
            key: const ValueKey('weight'),
            controller: _weight,
            keyboardType: TextInputType.number,
            label: l.weight,
            onSubmitted: (_) => _done(),
          ),
        ],
      ),
      actions: [
        KButton(
          label: AppLocalizations.of(context).cancel,
          tone: KTone.quiet,
          onPressed: () => Navigator.of(context).pop(),
        ),
        KButton(key: const ValueKey('word-done'), label: l.addWord, tone: KTone.primary, onPressed: _done),
      ],
    );
  }
}
