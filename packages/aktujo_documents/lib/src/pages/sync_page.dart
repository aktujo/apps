// SPDX-License-Identifier: MIT
import 'package:flutter/services.dart';
import 'package:kernoid_l10n/l10n/app_localizations.dart';
import 'package:kernoid_shell/app/format.dart';
import 'package:kernoid_shell/widgets/states.dart';
import 'package:kernoid_ui/ui.dart';

import '../archive.dart';
import '../l10n/documents_localizations.dart';
import '../ui/held.dart';
import '../ui/parts.dart';

/// Sync and sharing of a space: starting it through a relay (the recovery code shown once), syncing now, inviting
/// devices and people with what they may do, and its members.
class SyncPage extends StatefulWidget {
  const SyncPage({super.key, required this.archive, required this.space});

  final Archive archive;
  final String space;

  @override
  State<SyncPage> createState() => _SyncPageState();
}

class _SyncPageState extends State<SyncPage> {
  SpaceItem? _space;
  List<MemberItem> _members = [];
  String? _problem;

  /// Why the space could not be shown.
  Object? _failure;
  bool _busy = false;

  /// Whether the invitation is for another person, and what it allows.
  bool _anotherPerson = false;
  final _permissions = <String>{'write'};
  final _relay = TextEditingController();
  final _foundingKey = TextEditingController();
  final _name = TextEditingController();

  Archive get _archive => widget.archive;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _relay.dispose();
    _foundingKey.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final spaces = await _archive.spaces();
      final space = spaces.where((s) => s.id == widget.space).firstOrNull;
      final name = await _archive.deviceName();
      final members = space?.relay == null ? <MemberItem>[] : await _archive.members(space: widget.space);
      if (!mounted) return;
      setState(() {
        _space = space;
        _failure = null;
        _members = members;
        if (_name.text.isEmpty && name != null) _name.text = name;
      });
    } catch (error) {
      if (mounted) setState(() => _failure = error);
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) setState(() => _problem = failureText(AppLocalizations.of(context), error));
    }
    if (mounted) setState(() => _busy = false);
    await _load();
  }

  Future<void> _start() => _run(() async {
    final code = await _archive.startSync(
      space: widget.space,
      relay: _relay.text.trim(),
      foundingKey: _foundingKey.text.trim(),
      name: _name.text.trim(),
    );
    // Used up here: it is not kept, not even on this page.
    _foundingKey.clear();
    if (!mounted) return;
    final l = DocumentsLocalizations.of(context);
    await _show(l.syncCode, l.recoveryCodeHint, code);
  });

  Future<void> _syncNow() => _run(() async {
    final report = await _archive.syncNow(space: widget.space);
    if (!mounted) return;
    final l = DocumentsLocalizations.of(context);
    KToast.show(
      context,
      [l.syncReport(report.received, report.sent), if (report.added > 0) l.syncAdded(report.added)].join(' · '),
    );
  });

  Future<void> _invite() => _run(() async {
    final invitation = await _archive.invite(
      space: widget.space,
      anotherPerson: _anotherPerson,
      permissions: _permissions.toList(),
    );
    if (!mounted) return;
    final l = DocumentsLocalizations.of(context);
    await _show(l.syncInvitationField, l.syncInviteHint, invitation);
  });

  Future<void> _removePerson(MemberItem person) async {
    final leaving = await showKDialog<String>(
      context,
      builder: (_) => _Leaving(person: person, others: _members.where((m) => m.id != person.id).toList()),
    );
    if (leaving == null) return;
    await _run(() async {
      String? confirmed;
      while (true) {
        final held = await _archive.removeMember(
          space: widget.space,
          member: person.id,
          leaving: leaving,
          confirmed: confirmed,
        );
        if (held == null || !mounted) return;
        // What is not shown yet of their documents is shown before they are deleted – and anew if more came meanwhile.
        final l = DocumentsLocalizations.of(context);
        final sure = await confirmAction(
          context,
          text: l.heldConfirmPerson(person.name ?? l.aPerson, heldBy(context, held)),
          confirm: l.docPurge,
          danger: true,
        );
        if (!sure || !mounted) return;
        confirmed = held.code;
      }
    });
  }

  Future<void> _removeDevice(DeviceItem device) async {
    final l = DocumentsLocalizations.of(context);
    final sure = await confirmAction(
      context,
      text: l.syncRemoveConfirm(device.name ?? l.aDevice),
      confirm: l.syncRemove,
      danger: true,
    );
    if (sure) await _run(() => _archive.removeMember(space: widget.space, member: device.id));
  }

  /// Shows a secret – a recovery code, an invitation – to copy, once; only its button closes it.
  Future<void> _show(String title, String hint, String text) {
    final kit = AppLocalizations.of(context);
    return showKDialog<void>(
      context,
      dismissible: false,
      builder: (context) => KDialog(
        title: title,
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Muted(hint),
            const SizedBox(height: 12),
            KSelectable.text(
              text,
              key: const ValueKey('secret'),
              style: KText.mono(context.k).copyWith(color: context.k.text),
            ),
          ],
        ),
        actions: [
          KButton(
            label: kit.copy,
            icon: KIcons.copy,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: text));
              if (context.mounted) KToast.show(context, kit.copied);
            },
          ),
          KButton(
            key: const ValueKey('secret-done'),
            label: kit.done,
            tone: KTone.primary,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  String _may(DocumentsLocalizations l, Set<String> permissions) => permissions.isEmpty
      ? l.onlyReads
      : [
          if (permissions.contains('write')) l.permissionsWrite,
          if (permissions.contains('members')) l.permissionsMembers,
          if (permissions.contains('purge')) l.permissionsPurge,
        ].join(' · ');

  @override
  Widget build(BuildContext context) {
    final l = DocumentsLocalizations.of(context);
    final space = _space;
    return KScaffold(
      topBar: KTopBar(title: l.syncTitle),
      body: space == null
          ? (_failure == null ? const KLoading() : ErrorView(error: _failure!, onRetry: _load))
          : PageList(
              children: [
                Muted(l.syncHint),
                if (_problem != null)
                  Problem(_problem!)
                else if (_failure != null)
                  Problem(failureText(AppLocalizations.of(context), _failure!)),
                const SizedBox(height: 16),
                if (space.relay == null) ..._notSynced(l) else ..._synced(l, space),
              ],
            ),
    );
  }

  List<Widget> _notSynced(DocumentsLocalizations l) => [
    KTextField(
      key: const ValueKey('relay'),
      controller: _relay,
      keyboardType: TextInputType.url,
      autocorrect: false,
      label: l.syncRelay,
      hint: 'https://example.org/relay/aktujo',
      helper: l.syncRelayHint,
    ),
    const SizedBox(height: 12),
    KTextField(
      key: const ValueKey('founding-key'),
      controller: _foundingKey,
      obscureText: true,
      label: l.syncFoundingKey,
      helper: l.syncFoundingKeyHint,
    ),
    const SizedBox(height: 12),
    KTextField(
      key: const ValueKey('device-name'),
      controller: _name,
      label: l.settingsDeviceName,
      helper: l.deviceNameHint,
    ),
    const SizedBox(height: 16),
    Align(
      alignment: Alignment.centerLeft,
      child: KButton(label: l.syncStart, tone: KTone.primary, busy: _busy, onPressed: _busy ? null : _start),
    ),
  ];

  List<Widget> _synced(DocumentsLocalizations l, SpaceItem space) {
    final at = space.syncedAt;
    final manages = space.permissions.contains('members');
    return [
      KSection(
        title: space.relay!,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (space.waiting) Text(l.waitingToBeAdded) else Muted(_may(l, space.permissions)),
            if (space.syncProblem != null)
              Problem(space.syncProblem!)
            else
              Muted(
                at == null
                    ? l.notSynced
                    : l.syncedAt(shortDate(context, DateTime.fromMillisecondsSinceEpoch(at).toIso8601String())),
              ),
            if (space.queued > 0) Muted(l.syncQueued(space.queued)),
            const SizedBox(height: 12),
            KButton(label: l.syncNow, icon: KIcons.refreshCw, busy: _busy, onPressed: _busy ? null : _syncNow),
          ],
        ),
      ),
      if (manages)
        KSection(
          title: l.syncInvite,
          description: l.syncInviteHint,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Muted(l.inviteFor),
              KRadioRow<bool>(
                value: false,
                groupValue: _anotherPerson,
                onChanged: (_) => setState(() => _anotherPerson = false),
                child: Text(l.syncInviteDevice),
              ),
              KRadioRow<bool>(
                value: true,
                groupValue: _anotherPerson,
                onChanged: (_) => setState(() => _anotherPerson = true),
                child: Text(l.syncInvitePerson),
              ),
              const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: KDivider()),
              // Only what this device may do itself can be passed on.
              for (final (permission, label) in [
                ('write', l.permissionsWrite),
                ('members', l.permissionsMembers),
                ('purge', l.permissionsPurge),
              ])
                if (space.permissions.contains(permission))
                  KToggleRow(
                    key: ValueKey('may-$permission'),
                    checkbox: true,
                    title: Text(label),
                    value: _permissions.contains(permission),
                    onChanged: (on) =>
                        setState(() => on ? _permissions.add(permission) : _permissions.remove(permission)),
                  ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: KButton(
                  key: const ValueKey('invite'),
                  label: l.syncInvite,
                  icon: KIcons.userPlus,
                  tone: KTone.primary,
                  onPressed: _busy ? null : _invite,
                ),
              ),
            ],
          ),
        ),
      if (_members.isNotEmpty)
        KSection(
          title: l.syncMembers,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final person in _members) ..._person(l, person, manages)],
          ),
        ),
    ];
  }

  List<Widget> _person(DocumentsLocalizations l, MemberItem person, bool manages) {
    final name = person.name ?? (person.you ? l.you : l.aPerson);
    final devices = person.devices.where((d) => !d.recovery).length;
    return [
      KListRow(
        key: ValueKey('person-${person.id}'),
        dense: true,
        leading: KAvatar(name: name, size: 28),
        title: Text(person.you && person.name != null ? '$name (${l.you})' : name),
        trailing: manages && !person.you
            ? KIconButton(icon: KIcons.x, tooltip: l.personRemove(name), onPressed: () => _removePerson(person))
            : null,
      ),
      for (final device in person.devices)
        KListRow(
          dense: true,
          indent: 40,
          title: Text(device.recovery ? l.syncCode : device.name ?? l.aDevice),
          subtitle: device.recovery
              ? null
              : Text([_may(l, device.permissions), if (device.isThis) l.syncThisDevice].join(' · ')),
          // A person's last device goes with the person.
          trailing: manages && !device.isThis && !device.recovery && devices > 1
              ? KIconButton(icon: KIcons.x, tooltip: l.deviceRemove, onPressed: () => _removeDevice(device))
              : null,
        ),
    ];
  }
}

/// Asks what happens to the documents of a person who is removed; pops with the choice, none if cancelled.
class _Leaving extends StatefulWidget {
  const _Leaving({required this.person, required this.others});

  final MemberItem person;
  final List<MemberItem> others;

  @override
  State<_Leaving> createState() => _LeavingState();
}

class _LeavingState extends State<_Leaving> {
  String _leaving = 'space';

  @override
  Widget build(BuildContext context) {
    final l = DocumentsLocalizations.of(context);
    final name = widget.person.name ?? l.aPerson;
    return KDialog(
      title: l.personRemove(name),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.personDocuments(name)),
          const SizedBox(height: 8),
          for (final (value, label) in [
            ('space', l.leavingSpace),
            for (final other in widget.others)
              (other.id, other.you ? l.leavingYou : l.leavingTo(other.name ?? l.aPerson)),
            ('erase', l.leavingErase),
          ])
            KRadioRow<String>(
              key: ValueKey('leaving-$value'),
              value: value,
              groupValue: _leaving,
              onChanged: (chosen) => setState(() => _leaving = chosen),
              child: Text(label),
            ),
          if (_leaving == 'erase') Problem(l.leavingEraseHint),
        ],
      ),
      actions: [
        KButton(
          label: AppLocalizations.of(context).cancel,
          tone: KTone.quiet,
          onPressed: () => Navigator.of(context).pop(),
        ),
        KButton(
          key: const ValueKey('leaving-done'),
          label: l.syncRemove,
          tone: KTone.danger,
          onPressed: () => Navigator.of(context).pop(_leaving),
        ),
      ],
    );
  }
}
