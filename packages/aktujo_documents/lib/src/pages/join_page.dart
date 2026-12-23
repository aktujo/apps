// SPDX-License-Identifier: MIT
import 'package:kernoid_l10n/l10n/app_localizations.dart';
import 'package:kernoid_shell/app/format.dart';
import 'package:kernoid_ui/ui.dart';

import '../archive.dart';
import '../l10n/documents_localizations.dart';
import '../ui/parts.dart';

/// Joining a space with an invitation, or bringing one back with its recovery code. Pops with the space's identity.
class JoinPage extends StatefulWidget {
  const JoinPage({super.key, required this.archive});

  final Archive archive;

  @override
  State<JoinPage> createState() => _JoinPageState();
}

class _JoinPageState extends State<JoinPage> {
  final _invitation = TextEditingController();
  final _name = TextEditingController();
  final _relay = TextEditingController();
  final _space = TextEditingController();
  final _code = TextEditingController();
  String? _problem;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    widget.archive.deviceName().then((name) {
      if (mounted && name != null && _name.text.isEmpty) _name.text = name;
    }).ignore();
  }

  @override
  void dispose() {
    for (final text in [_invitation, _name, _relay, _space, _code]) {
      text.dispose();
    }
    super.dispose();
  }

  Future<void> _run(Future<String> Function() action) async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      final space = await action();
      if (mounted) Navigator.of(context).pop(space);
    } catch (error) {
      if (mounted) setState(() => _problem = failureText(AppLocalizations.of(context), error));
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<String> _recover() async {
    final space = _space.text.trim();
    await widget.archive.recover(
      relay: _relay.text.trim(),
      space: space,
      code: _code.text.trim(),
      name: _name.text.trim(),
    );
    return space;
  }

  @override
  Widget build(BuildContext context) {
    final l = DocumentsLocalizations.of(context);
    const gap = SizedBox(height: 12);
    return KScaffold(
      topBar: KTopBar(title: l.settingsJoin),
      body: PageList(
        children: [
          if (_problem != null) Problem(_problem!),
          KTextField(
            key: const ValueKey('device-name'),
            controller: _name,
            label: l.settingsDeviceName,
            helper: l.deviceNameHint,
          ),
          const SizedBox(height: 16),
          KSection(
            title: l.settingsJoin,
            description: l.settingsJoinHint,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                KTextField(
                  key: const ValueKey('invitation'),
                  controller: _invitation,
                  label: l.syncInvitationField,
                  maxLines: 3,
                  minLines: 1,
                  autocorrect: false,
                ),
                gap,
                KButton(
                  key: const ValueKey('join'),
                  label: l.syncJoin,
                  tone: KTone.primary,
                  onPressed: _busy
                      ? null
                      : () => _run(
                          () => widget.archive.join(invitation: _invitation.text.trim(), name: _name.text.trim()),
                        ),
                ),
              ],
            ),
          ),
          KSection(
            title: l.recover,
            description: l.recoverHint,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                KTextField(
                  key: const ValueKey('recover-relay'),
                  controller: _relay,
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  label: l.syncRelay,
                ),
                gap,
                KTextField(
                  key: const ValueKey('recover-space'),
                  controller: _space,
                  autocorrect: false,
                  label: l.spaceId,
                ),
                gap,
                KTextField(
                  key: const ValueKey('recover-code'),
                  controller: _code,
                  autocorrect: false,
                  label: l.syncCode,
                ),
                gap,
                KButton(
                  key: const ValueKey('recover'),
                  label: l.syncRecover,
                  onPressed: _busy ? null : () => _run(_recover),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
