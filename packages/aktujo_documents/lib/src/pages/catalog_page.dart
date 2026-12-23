// SPDX-License-Identifier: MIT
import 'package:kernoid_l10n/l10n/app_localizations.dart';
import 'package:kernoid_shell/app/format.dart';
import 'package:kernoid_ui/ui.dart';

import '../archive.dart';
import '../l10n/documents_localizations.dart';
import '../ui/parts.dart';

/// The templates of the catalogs this device uses, for a space: what taking one over does, and taking it; and the
/// sources themselves.
class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key, required this.archive, required this.space});

  final Archive archive;
  final String space;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  CatalogItem? _catalog;
  List<SourceItem> _sources = [];
  String? _problem;
  bool _loading = true;

  Archive get _archive => widget.archive;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    var sources = _sources;
    CatalogItem? catalog;
    Object? problem;
    try {
      sources = await _archive.sources();
      if (mounted) setState(() => _sources = sources);
      catalog = await _archive.catalog(space: widget.space);
    } catch (error) {
      problem = error;
    }
    if (!mounted) return;
    setState(() {
      _catalog = catalog;
      _problem = problem == null ? null : failureText(AppLocalizations.of(context), problem);
      _loading = false;
    });
  }

  /// Does something and reads the catalogs again; what goes wrong is said.
  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      if (mounted) setState(() => _problem = failureText(AppLocalizations.of(context), error));
      return;
    }
    await _load();
  }

  String _step(DocumentsLocalizations l, String step) => switch (step) {
    'new' => l.stepNew,
    'same' => l.stepSame,
    'replace' => l.stepReplace,
    'merge' => l.stepMerge,
    _ => l.stepGone,
  };

  Future<void> _take(TemplateItem template) async {
    final l = DocumentsLocalizations.of(context);
    List<PlannedItem> plan;
    try {
      plan = await _archive.takeTemplate(space: widget.space, source: template.source, id: template.id, take: false);
    } catch (error) {
      if (mounted) setState(() => _problem = failureText(AppLocalizations.of(context), error));
      return;
    }
    if (!mounted) return;
    final take = await showKDialog<bool>(
      context,
      builder: (context) => KDialog(
        title: '${template.name} – ${l.plan}',
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final kind in plan)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(kind.name, style: KText.label(context.k)),
                    Muted(
                      [
                        _step(l, kind.step),
                        if (kind.conflicts.isNotEmpty) l.keptHere(kind.conflicts.join(', ')),
                      ].join(' · '),
                    ),
                  ],
                ),
              ),
          ],
        ),
        actions: [
          KButton(
            label: AppLocalizations.of(context).cancel,
            tone: KTone.quiet,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          KButton(
            key: const ValueKey('take'),
            label: template.standing == 'update' ? l.update : l.catalogTake,
            tone: KTone.primary,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (take != true) return;
    await _run(() => _archive.takeTemplate(space: widget.space, source: template.source, id: template.id, take: true));
  }

  Future<void> _addSource() async {
    final l = DocumentsLocalizations.of(context);
    final url = await askText(context, title: l.addSource, label: l.sourceAddress, confirm: l.addSource);
    if (url == null) return;
    await _run(() => _archive.addSource(url: url));
  }

  @override
  Widget build(BuildContext context) {
    final l = DocumentsLocalizations.of(context);
    final catalog = _catalog;
    return KScaffold(
      topBar: KTopBar(title: l.catalog),
      body: PageList(
        children: [
          Muted(l.catalogIntro),
          if (_problem != null) Problem(_problem!),
          if (_loading) const Padding(padding: EdgeInsets.all(24), child: KLoading()),
          if (catalog != null) ...[
            for (final problem in catalog.problems) Problem(problem),
            for (final template in catalog.templates)
              KCard(
                key: ValueKey('template-${template.id}'),
                margin: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(template.name, style: KText.heading(context.k)),
                          if (template.description.isNotEmpty) Muted(template.description),
                          Muted(template.kinds.join(', ')),
                          Muted(
                            '${template.sourceName} · ${switch (template.standing) {
                              'taken' => l.standingTaken,
                              'update' => l.standingUpdate,
                              _ => l.catalogStepNew,
                            }}',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (template.standing == 'taken')
                      Icon(KIcons.check, size: KSize.icon, color: context.k.muted, semanticLabel: l.standingTaken)
                    else
                      KButton(
                        label: template.standing == 'update' ? l.update : l.catalogTake,
                        tone: KTone.primary,
                        onPressed: () => _take(template),
                      ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 24),
          KSection(
            title: l.sources,
            description: l.sourcesIntro,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final source in _sources)
                  Row(
                    children: [
                      Expanded(
                        child: KToggleRow(
                          title: Text(source.url),
                          subtitle: source.official ? Text(l.sourcesOfficial) : null,
                          value: source.active,
                          onChanged: (on) => _run(() => _archive.setSource(url: source.url, active: on)),
                        ),
                      ),
                      if (!source.official)
                        KIconButton(
                          icon: KIcons.trash2,
                          tooltip: l.sourcesRemove,
                          onPressed: () => _run(() => _archive.removeSource(url: source.url)),
                        ),
                    ],
                  ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: KButton(label: l.addSource, icon: KIcons.plus, onPressed: _addSource),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
