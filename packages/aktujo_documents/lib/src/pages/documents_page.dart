// SPDX-License-Identifier: MIT
import 'dart:async';

import 'package:file_selector/file_selector.dart';
import 'package:kernoid_l10n/l10n/app_localizations.dart';
import 'package:kernoid_shell/app/format.dart';
import 'package:kernoid_shell/widgets/states.dart';
import 'package:kernoid_ui/ui.dart';

import '../archive.dart';
import '../export.dart';
import '../l10n/documents_localizations.dart';
import '../ui/held.dart';
import '../ui/parts.dart';
import 'document_page.dart';
import 'join_page.dart';
import 'kinds_page.dart';
import 'scan_page.dart';
import 'sync_page.dart';

/// The archive: its spaces with their folders, the documents of the chosen one, search, adding files and the bin.
class DocumentsPage extends StatefulWidget {
  const DocumentsPage({super.key, required this.archive, this.pickFiles, this.saveTo, this.pickZip});

  final Archive archive;

  /// How files are chosen – the system's dialog, or paths given by a test.
  final Future<List<String>> Function()? pickFiles;

  /// Where an export is saved on a computer, and which export is read in – the system's dialogs, or paths given by a
  /// test.
  final Future<String?> Function(String suggested)? saveTo;
  final Future<String?> Function()? pickZip;

  @override
  State<DocumentsPage> createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> {
  /// From this width on, the spaces and folders stand beside the documents.
  static const _wide = 700.0;

  List<SpaceItem>? _spaces;
  String? _space;
  List<FolderItem> _folders = [];
  String? _folder;
  List<DocumentItem>? _documents;
  final _words = TextEditingController();
  String _typedLast = '';
  bool _bin = false;

  /// Whether the words are more than the search takes.
  bool _tooMuch = false;

  /// Why the archive could not be read; what a person did and what came of it is a note of the kit's.
  Object? _failure;
  Timer? _searching;
  Timer? _refresh;

  /// Counts the lists asked for: an older answer that comes late is dropped.
  int _asked = 0;

  Archive get _archive => widget.archive;

  SpaceItem? get _chosen => _spaces?.where((s) => s.id == _space).firstOrNull;

  @override
  void initState() {
    super.initState();
    _words.addListener(_typed);
    _load();
    // What is read or synchronised in the background shows as it is done.
    _refresh = Timer.periodic(const Duration(seconds: 3), (_) {
      if (_documents?.any((d) => d.reading == 'waiting' || d.reading == 'reading') ?? false) {
        _loadDocuments();
      } else if (_spaces?.any((s) => s.relay != null) ?? false) {
        _load();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Names of kinds and fields in the app's language.
    _archive.setLanguage(Localizations.localeOf(context).languageCode).ignore();
  }

  @override
  void dispose() {
    _searching?.cancel();
    _refresh?.cancel();
    _words.dispose();
    super.dispose();
  }

  /// Does what a person chose; what goes wrong is said.
  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      if (mounted) KToast.show(context, failureText(AppLocalizations.of(context), error));
    }
  }

  /// Reads from the archive – by itself too, every few seconds: what goes wrong stands on the page until it goes well.
  Future<void> _read(Future<void> Function() action) async {
    try {
      await action();
      if (mounted && _failure != null) setState(() => _failure = null);
    } catch (error) {
      if (mounted) setState(() => _failure = error);
    }
  }

  /// Searches as one types, after a pause.
  void _typed() {
    // The controller tells of a moved cursor too.
    if (_words.text == _typedLast) return;
    _typedLast = _words.text;
    _searching?.cancel();
    _searching = Timer(const Duration(milliseconds: 250), _loadDocuments);
  }

  void _searchNow() {
    _searching?.cancel();
    _loadDocuments();
  }

  Future<void> _load() => _read(() async {
    final spaces = await _archive.spaces();
    if (!mounted) return;
    setState(() {
      _spaces = spaces;
      if (!spaces.any((s) => s.id == _space)) {
        _space = spaces.firstOrNull?.id;
        _folder = null;
      }
    });
    await _readDocuments();
  });

  Future<void> _loadDocuments() => _read(_readDocuments);

  Future<void> _readDocuments() async {
    final space = _space;
    if (space == null) return;
    final asked = ++_asked;
    final folders = await _archive.folders(space: space);
    final folder = folders.any((f) => f.id == _folder) ? _folder : null;
    List<DocumentItem>? documents;
    try {
      documents = await _archive.documents(space: space, words: _words.text, folder: folder, bin: _bin);
    } catch (error) {
      if (!errorText(error).startsWith('search:')) rethrow;
    }
    if (!mounted || asked != _asked) return;
    setState(() {
      _folders = folders;
      _folder = folder;
      _tooMuch = documents == null;
      // While the words cannot be searched for, the list stays as it was.
      if (documents != null) _documents = documents;
    });
  }

  void _choose(String space, [String? folder]) {
    setState(() {
      if (space != _space) _documents = null;
      _space = space;
      _folder = folder;
    });
    _loadDocuments();
  }

  Future<T?> _show<T>(Widget page) => Navigator.of(context).push<T>(KPageRoute(builder: (_) => page));

  Future<void> _foundSpace() async {
    final l = DocumentsLocalizations.of(context);
    final name = await askText(context, title: l.spaceNew, label: l.spaceName, confirm: l.spaceFound);
    if (name == null) return;
    await _run(() async {
      _space = await _archive.foundSpace(name: name);
      _folder = null;
      await _load();
    });
  }

  Future<void> _join() async {
    final space = await _show<String>(JoinPage(archive: _archive));
    if (space == null || !mounted) return;
    _space = space;
    _folder = null;
    await _load();
  }

  Future<void> _import() => _run(() async {
    final result = await importSpace(context, _archive, pickZip: widget.pickZip);
    if (result == null) return;
    _space = result;
    _folder = null;
    await _load();
  });

  Future<void> _export() => _run(() async {
    await exportSpace(context, _archive, _space!, saveTo: widget.saveTo);
  });

  Future<List<String>> _pick() async {
    const group = XTypeGroup(
      label: 'PDF, PNG, JPEG, TIFF',
      extensions: ['pdf', 'png', 'jpg', 'jpeg', 'tif', 'tiff'],
      mimeTypes: ['application/pdf', 'image/png', 'image/jpeg', 'image/tiff'],
      uniformTypeIdentifiers: ['com.adobe.pdf', 'public.png', 'public.jpeg', 'public.tiff'],
    );
    final files = await openFiles(acceptedTypeGroups: [group]);
    return files.map((f) => f.path).toList();
  }

  Future<void> _addFiles() => _run(() async {
    final space = _space!;
    final paths = await (widget.pickFiles ?? _pick)();
    if (paths.isEmpty) return;
    final added = await _archive.addFiles(space: space, paths: paths);
    if (mounted) KToast.show(context, DocumentsLocalizations.of(context).docAdded(added));
    await _load();
  });

  Future<void> _scan() async {
    final space = _space!;
    final id = await _show<String>(ScanPage(archive: _archive, space: space));
    if (id != null) await _show<void>(DocumentPage(archive: _archive, space: space, document: id));
    await _load();
  }

  Future<void> _open(DocumentItem item) async {
    await _show<void>(DocumentPage(archive: _archive, space: item.space, document: item.id));
    await _load();
  }

  Future<void> _openKinds() async {
    await _show<void>(KindsPage(archive: _archive, space: _space!));
    await _load();
  }

  Future<void> _openSync() async {
    await _show<void>(SyncPage(archive: _archive, space: _space!));
    await _load();
  }

  Future<void> _folderMenu(BuildContext context, FolderItem folder, Offset position) async {
    final l = DocumentsLocalizations.of(context);
    final space = _space!;
    final chosen = await showPointMenu<String>(
      context,
      position: position,
      items: [('rename', KIcons.pencil, l.folderRename, false), ('remove', KIcons.folderX, l.folderRemove, true)],
    );
    if (!context.mounted) return;
    if (chosen == 'rename') {
      final name = await askText(
        context,
        title: l.folderRename,
        label: l.folderName,
        initial: folder.name,
        confirm: AppLocalizations.of(context).save,
      );
      if (name == null) return;
      await _run(() => _archive.renameFolder(space: space, folder: folder.id, name: name));
    } else if (chosen == 'remove') {
      final text = l.folderRemoveConfirm(folder.name);
      if (!await confirmAction(context, text: text, confirm: l.folderRemove, danger: true)) return;
      await _run(() => _archive.removeFolder(space: space, folder: folder.id));
    }
    await _loadDocuments();
  }

  /// The spaces with their folders on a narrow window: a page of its own, closed by a choice.
  Future<void> _showSpaces() async {
    final l = DocumentsLocalizations.of(context);
    final action = await _show<VoidCallback>(
      StatefulBuilder(
        builder: (context, rebuild) => KScaffold(
          topBar: KTopBar(title: l.spaces),
          body: _side(
            context,
            (action) => Navigator.of(context).pop(action),
            changed: () {
              if (context.mounted) rebuild(() {});
            },
          ),
        ),
      ),
    );
    if (mounted) action?.call();
  }

  /// The spaces, the folders of the chosen one, and the ways to a new one. [run] does what was chosen; [changed]
  /// is told when a folder was renamed or removed.
  Widget _side(BuildContext context, void Function(VoidCallback action) run, {VoidCallback? changed}) {
    final l = DocumentsLocalizations.of(context);
    final space = _space;
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        KOverline(l.spaces),
        for (final item in _spaces ?? const <SpaceItem>[]) ...[
          KSideItem(
            key: ValueKey('space-${item.id}'),
            icon: item.waiting
                ? KIcons.clock
                : item.relay == null
                ? KIcons.archive
                : KIcons.refreshCw,
            label: item.name.isEmpty ? '…' : item.name,
            count: item.documents,
            selected: item.id == space && _folder == null,
            onTap: () => run(() => _choose(item.id)),
          ),
          if (item.id == space)
            for (final folder in _folders)
              KSideItem(
                key: ValueKey('folder-${folder.id}'),
                icon: KIcons.folder,
                label: folder.name,
                indent: 16,
                selected: folder.id == _folder,
                onTap: () => run(() => _choose(item.id, folder.id)),
                onMenu: (position) async {
                  await _folderMenu(context, folder, position);
                  changed?.call();
                },
              ),
        ],
        const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: KDivider()),
        KSideItem(icon: KIcons.plus, label: l.spaceNew, onTap: () => run(_foundSpace)),
        KSideItem(icon: KIcons.userPlus, label: l.settingsJoin, onTap: () => run(_join)),
        KSideItem(icon: KIcons.upload, label: l.importTitle, onTap: () => run(_import)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_spaces == null) {
      return KScaffold(
        body: _failure == null ? const KLoading() : ErrorView(error: _failure!, onRetry: _load),
      );
    }
    return LayoutBuilder(builder: (context, room) => _page(context, room.maxWidth >= _wide));
  }

  Widget _page(BuildContext context, bool wide) {
    final l = DocumentsLocalizations.of(context);
    final k = context.k;
    final space = _chosen;
    if (space == null) {
      return KScaffold(
        body: _FirstSpace(onFound: _foundSpace, onJoin: _join, onImport: _import),
      );
    }
    final folder = _folders.where((f) => f.id == _folder).firstOrNull;
    final list = KScaffold(
      topBar: KTopBar(
        leading: wide ? null : KIconButton(icon: KIcons.folderTree, tooltip: l.spacesShow, onPressed: _showSpaces),
        title: [space.name.isEmpty ? '…' : space.name, ?folder?.name].join(' / '),
        actions: [
          KIconButton(
            icon: KIcons.trash2,
            tooltip: l.bin,
            active: _bin,
            onPressed: () {
              setState(() => _bin = !_bin);
              _loadDocuments();
            },
          ),
          KIconButton(icon: KIcons.listChecks, tooltip: l.kindsTitle, onPressed: _openKinds),
          KIconButton(
            icon: space.relay == null ? KIcons.share2 : KIcons.refreshCw,
            tooltip: l.syncTitle,
            onPressed: _openSync,
          ),
          KMenuButton<String>(
            tooltip: l.more,
            items: () => [KMenuItem(value: 'export', label: l.spaceExport, icon: KIcons.download)],
            onSelected: (_) => _export(),
          ),
        ],
      ),
      // Nothing can be added before this device is let in.
      floating: space.waiting
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                KFloatingButton(icon: KIcons.imageUp, tooltip: l.scan, onPressed: _scan),
                const SizedBox(height: 12),
                KFloatingButton(icon: KIcons.plus, tooltip: l.docAdd, label: l.docAdd, onPressed: _addFiles),
              ],
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KSearchField(
            fieldKey: const ValueKey('search'),
            controller: _words,
            hint: _bin ? '${l.search} · ${l.bin}' : l.searchPlaceholder,
            onSubmitted: (_) => _searchNow(),
          ),
          if (_tooMuch || _failure != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Problem(_tooMuch ? l.searchTooMuch : failureText(AppLocalizations.of(context), _failure!)),
            ),
          if (space.heldBack case final held?)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Problem(heldBack(context, held), key: const ValueKey('held-back')),
            ),
          Expanded(child: space.waiting ? _waiting(l, space) : _list(l)),
        ],
      ),
    );
    if (!wide) return list;
    return Row(
      children: [
        Container(
          width: KSize.sideWidth,
          decoration: BoxDecoration(
            color: k.panel,
            border: Border(right: BorderSide(color: k.line)),
          ),
          child: SafeArea(right: false, child: _side(context, (action) => action())),
        ),
        Expanded(child: list),
      ],
    );
  }

  /// A space this device asked to join, until it is let in – and why the relay did not get the request, if so.
  Widget _waiting(DocumentsLocalizations l, SpaceItem space) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (space.syncProblem != null)
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Problem(space.syncProblem!)),
      Expanded(child: EmptyView(l.waitingToBeAdded, icon: KIcons.clock)),
    ],
  );

  Widget _list(DocumentsLocalizations l) {
    final documents = _documents;
    if (documents == null) return const KLoading();
    if (documents.isEmpty) {
      final all = _words.text.trim().isEmpty && !_bin && _folder == null;
      return all
          ? EmptyView(l.noDocuments, icon: KIcons.archive)
          : EmptyView(AppLocalizations.of(context).nothingFound, icon: KIcons.search);
    }
    return ListView.builder(
      // Room for the buttons that float above the last row.
      padding: const EdgeInsets.only(bottom: 140),
      itemCount: documents.length,
      itemBuilder: (context, i) =>
          _DocumentRow(key: ValueKey(documents[i].id), item: documents[i], onTap: () => _open(documents[i])),
    );
  }
}

/// What stands where there is no space yet.
class _FirstSpace extends StatelessWidget {
  const _FirstSpace({required this.onFound, required this.onJoin, required this.onImport});

  final VoidCallback onFound;
  final VoidCallback onJoin;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final l = DocumentsLocalizations.of(context);
    final k = context.k;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.tagline, style: KText.title(k), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Text(l.firstSpace, style: KText.body(k), textAlign: TextAlign.center),
              const SizedBox(height: 20),
              KButton(label: l.spaceNew, tone: KTone.primary, expand: true, onPressed: onFound),
              const SizedBox(height: 8),
              KButton(label: l.settingsJoin, expand: true, onPressed: onJoin),
              const SizedBox(height: 8),
              KButton(label: l.importTitle, tone: KTone.quiet, expand: true, onPressed: onImport),
            ],
          ),
        ),
      ),
    );
  }
}

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({super.key, required this.item, required this.onTap});

  final DocumentItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = DocumentsLocalizations.of(context);
    final state = switch (item.reading) {
      'waiting' => l.waiting,
      'reading' => l.reading,
      'failed' => l.failed,
      _ => null,
    };
    final details = [item.date, ?item.kind, ...item.folders.map((f) => f.name), ?state].join(' · ');
    return KListRow(
      divider: true,
      title: Text(item.title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(details, maxLines: 1), if (item.excerpt.isNotEmpty) Text(item.excerpt)],
      ),
      onTap: onTap,
    );
  }
}
