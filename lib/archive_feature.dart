// SPDX-License-Identifier: MIT
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kernoid_bridge/kernoid_bridge.dart';
import 'package:kernoid_l10n/l10n/app_localizations.dart';
import 'package:kernoid_shell/kernoid_shell.dart';
import 'package:kernoid_ui/ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path_provider/path_provider.dart';

/// Calls aktujo's part of the native library: JSON in, JSON out.
Future<dynamic> aktujo(String method, [Map<String, Object?> input = const {}]) async {
  final answer = await programCall(program: 'aktujo', method: method, input: utf8.encode(jsonEncode(input)));
  return jsonDecode(utf8.decode(answer));
}

/// Opens the archive in the app's folder; the key stays in the system's secure storage.
Future<void> openArchive() async {
  // The login keychain on macOS: the data protection keychain would need a signing team's entitlement.
  const storage = FlutterSecureStorage(
    mOptions: MacOsOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
      usesDataProtectionKeychain: false,
    ),
  );
  final folder = '${(await getApplicationSupportDirectory()).path}/archive';
  final key = await storage.read(key: 'aktujo-archive-key');
  final opened = await aktujo('open', {'folder': folder, 'key': key});
  if (key == null && opened['key'] != null) {
    await storage.write(key: 'aktujo-archive-key', value: opened['key'] as String);
  }
}

/// aktujo's archive – on the device, before anyone signs in (kernoid RFC 0011, 3).
class ArchiveFeature extends KFeature {
  const ArchiveFeature();

  @override
  String get id => 'archive';

  @override
  IconData get icon => LucideIcons.archive;

  @override
  String label(AppLocalizations l) => 'Archive';

  @override
  bool offeredBy(Kernoid account) => true;

  @override
  bool get onDevice => true;

  @override
  Widget pageOnDevice() => const SpacesPage();

  @override
  Widget page(Kernoid account) => const SpacesPage();
}

class SpacesPage extends StatefulWidget {
  const SpacesPage({super.key});

  @override
  State<SpacesPage> createState() => _SpacesPageState();
}

class _SpacesPageState extends State<SpacesPage> {
  List<dynamic>? _spaces;
  String? _problem;

  @override
  void initState() {
    super.initState();
    _load(open: true);
  }

  Future<void> _load({bool open = false}) async {
    try {
      if (open) await openArchive();
      final spaces = await aktujo('spaces') as List<dynamic>;
      if (mounted) setState(() => _spaces = spaces);
    } on KernoidError catch (error) {
      if (mounted) setState(() => _problem = error.message);
    }
  }

  Future<void> _found() async {
    try {
      await aktujo('found_space', {'name': 'Space ${(_spaces?.length ?? 0) + 1}'});
      await _load();
    } on KernoidError catch (error) {
      setState(() => _problem = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final spaces = _spaces;
    return KScaffold(
      topBar: KTopBar(
        title: 'Archive',
        actions: [
          KButton(
            key: const ValueKey('found-space'),
            label: 'Found a space',
            icon: LucideIcons.plus,
            onPressed: _found,
          ),
        ],
      ),
      body: _problem != null
          ? Center(child: Text(_problem!))
          : spaces == null
          ? const KLoading()
          : ListView(
              key: const ValueKey('spaces'),
              children: [
                for (final space in spaces)
                  KListRow(
                    title: Text((space['name'] as String?) ?? '…'),
                    subtitle: Text('${space['documents']} documents'),
                    leading: const Icon(LucideIcons.folder),
                  ),
              ],
            ),
    );
  }
}
