// SPDX-License-Identifier: MIT
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kernoid_l10n/l10n/app_localizations.dart';
import 'package:kernoid_shell/app/format.dart';
import 'package:kernoid_shell/widgets/states.dart';
import 'package:kernoid_ui/ui.dart';

import '../archive.dart';
import '../l10n/documents_localizations.dart';
import '../ui/parts.dart';
import 'corners_page.dart';

/// A scan: pages photographed or chosen, each shown as it will be – the sheet found and its perspective corrected (its
/// corners can be moved), turned, straightened, trimmed, grey or black and white – and saved as one PDF. Pops with the
/// new document's identity.
class ScanPage extends StatefulWidget {
  const ScanPage({super.key, required this.archive, required this.space, this.pickImages});

  final Archive archive;
  final String space;

  /// How images are chosen – the system's dialog, or paths given by a test.
  final Future<List<String>> Function()? pickImages;

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _Page {
  _Page(this.path);

  final String path;

  /// Quarter turns clockwise.
  int turn = 0;
  Uint8List? preview;
  bool failed = false;

  /// The corners of the sheet – found, or moved by hand; none: the whole photo.
  List<double>? corners;
}

class _ScanPageState extends State<ScanPage> {
  final List<_Page> _pages = [];
  final _title = TextEditingController();
  bool _deskew = true;
  bool _findSheet = true;
  String _colour = 'black_white';
  double _trim = 0;
  bool _busy = false;
  String? _problem;
  Timer? _rendering;
  int _generation = 0;

  /// Phones and tablets take photos; computers choose images.
  bool get _camera => Platform.isIOS || Platform.isAndroid;

  @override
  void dispose() {
    _title.dispose();
    _rendering?.cancel();
    super.dispose();
  }

  void _failed(Object error) {
    if (mounted) setState(() => _problem = failureText(AppLocalizations.of(context), error));
  }

  /// The corners a page is cut along: its own, if the sheet is to be found.
  List<double> _cornersOf(_Page page) => _findSheet ? page.corners ?? const [] : const [];

  ScanOptions _options({List<int> turns = const [], List<List<double>> corners = const []}) =>
      ScanOptions(deskew: _deskew, colour: _colour, trim: _trim, turns: turns, corners: corners);

  /// Renders every page anew, after a pause; an older round that is still running is left behind.
  void _render() {
    _rendering?.cancel();
    final generation = ++_generation;
    _rendering = Timer(const Duration(milliseconds: 250), () async {
      for (final page in List.of(_pages)) {
        try {
          final png = await scanPreview(
            path: page.path,
            turn: page.turn,
            corners: _cornersOf(page),
            options: _options(),
            width: 600,
          );
          if (!mounted || generation != _generation) return;
          setState(() {
            page.preview = png;
            page.failed = false;
          });
        } catch (error) {
          if (!mounted || generation != _generation) return;
          page.failed = true;
          _failed(error);
        }
      }
    });
  }

  Future<void> _add(List<String> paths) async {
    if (paths.isEmpty || !mounted) return;
    final added = paths.map(_Page.new).toList();
    setState(() {
      _pages.addAll(added);
      _problem = null;
    });
    // The sheet on each photo, found before it is shown.
    for (final page in added) {
      try {
        final found = await scanCorners(path: page.path);
        page.corners = found.isEmpty ? null : found;
      } catch (_) {
        // Shown as it is; the preview tells what is wrong with it.
      }
    }
    if (mounted) _render();
  }

  Future<void> _editCorners(_Page page) async {
    final chosen = await Navigator.of(context).push<List<double>>(
      KPageRoute(
        builder: (_) => CornersPage(path: page.path, corners: page.corners),
      ),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      page.corners = chosen.isEmpty ? null : chosen;
      page.preview = null;
      if (chosen.isNotEmpty) _findSheet = true;
    });
    _render();
  }

  Future<void> _photo() async {
    try {
      final photo = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 90);
      if (photo != null) await _add([photo.path]);
    } catch (error) {
      _failed(error);
    }
  }

  Future<List<String>> _chooseImages() async {
    const group = XTypeGroup(
      label: 'PNG, JPEG, TIFF',
      extensions: ['png', 'jpg', 'jpeg', 'tif', 'tiff'],
      mimeTypes: ['image/png', 'image/jpeg', 'image/tiff'],
      uniformTypeIdentifiers: ['public.png', 'public.jpeg', 'public.tiff'],
    );
    final files = await openFiles(acceptedTypeGroups: [group]);
    return files.map((f) => f.path).toList();
  }

  Future<void> _choose() async => await _add(await (widget.pickImages ?? _chooseImages)());

  void _move(int at, int by) {
    final to = at + by;
    if (to < 0 || to >= _pages.length) return;
    setState(() => _pages.insert(to, _pages.removeAt(at)));
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      final id = await widget.archive.addScan(
        space: widget.space,
        paths: _pages.map((p) => p.path).toList(),
        title: _title.text.trim(),
        options: _options(turns: _pages.map((p) => p.turn).toList(), corners: _pages.map(_cornersOf).toList()),
      );
      if (mounted) Navigator.of(context).pop(id);
    } catch (error) {
      _failed(error);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = DocumentsLocalizations.of(context);
    return KScaffold(
      topBar: KTopBar(title: l.scan),
      body: PageList(
        children: [
          Muted(l.scanHint),
          if (_problem != null) Problem(_problem!),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (_camera) KButton(label: l.takePhoto, icon: KIcons.plus, tone: KTone.primary, onPressed: _photo),
              KButton(label: l.chooseImages, icon: KIcons.image, onPressed: _choose),
            ],
          ),
          const SizedBox(height: 12),
          KToggleRow(
            title: Text(l.improveCorners),
            value: _findSheet,
            onChanged: (on) {
              setState(() => _findSheet = on);
              _render();
            },
          ),
          KToggleRow(
            title: Text(l.improveDeskew),
            value: _deskew,
            onChanged: (on) {
              setState(() => _deskew = on);
              _render();
            },
          ),
          const SizedBox(height: 8),
          Muted(l.improveColour),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: KSegmented<String>(
              options: [
                ('keep', l.improveColourKeep),
                ('grey', l.improveColourGrey),
                ('black_white', l.improveColourBlackWhite),
              ],
              value: _colour,
              onChanged: (colour) {
                setState(() => _colour = colour);
                _render();
              },
            ),
          ),
          const SizedBox(height: 12),
          Muted('${l.trim}: ${l.trimmed((_trim * 100).round())}'),
          ShareSlider(
            label: l.trim,
            value: _trim,
            max: 0.2,
            onChanged: (value) => setState(() => _trim = value),
            onChangeEnd: _render,
          ),
          if (_pages.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: EmptyView(l.noPages, icon: KIcons.image),
            ),
          for (final (i, page) in _pages.indexed) _page(l, i, page),
          const SizedBox(height: 16),
          KTextField(key: const ValueKey('scan-title'), controller: _title, label: l.docTitle, hint: l.scan),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: KButton(
              key: const ValueKey('scan-save'),
              label: l.saveScan,
              tone: KTone.primary,
              busy: _busy,
              onPressed: _busy || _pages.isEmpty ? null : _save,
            ),
          ),
        ],
      ),
    );
  }

  Widget _page(DocumentsLocalizations l, int i, _Page page) => KCard(
    key: ObjectKey(page),
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.all(8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const SizedBox(width: 8),
            Expanded(child: Text(l.page(i + 1), style: KText.label(context.k))),
            KIconButton(icon: KIcons.pencil, tooltip: l.corners, onPressed: () => _editCorners(page)),
            // The icon turns to the left, and so does the page.
            KIconButton(
              icon: KIcons.rotateCcw,
              tooltip: l.turn,
              onPressed: () {
                setState(() => page.turn = (page.turn + 3) % 4);
                _render();
              },
            ),
            KMenuButton<String>(
              tooltip: l.more,
              items: () => [
                KMenuItem(value: 'up', label: l.moveUp, enabled: i > 0),
                KMenuItem(value: 'down', label: l.moveDown, enabled: i < _pages.length - 1),
                KMenuItem(
                  value: 'remove',
                  label: AppLocalizations.of(context).remove,
                  icon: KIcons.trash2,
                  danger: true,
                ),
              ],
              onSelected: (chosen) => switch (chosen) {
                'up' => _move(i, -1),
                'down' => _move(i, 1),
                _ => setState(() => _pages.remove(page)),
              },
            ),
          ],
        ),
        if (page.preview != null)
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 420),
            child: Image.memory(page.preview!, gaplessPlayback: true, semanticLabel: l.page(i + 1)),
          )
        else
          SizedBox(height: 120, child: page.failed ? Icon(KIcons.imageOff, color: context.k.muted) : const KLoading()),
      ],
    ),
  );
}
