// SPDX-License-Identifier: MIT
import 'package:intl/intl.dart';
import 'package:kernoid_ui/ui.dart';

import '../archive.dart';
import '../l10n/documents_localizations.dart';

String _day(BuildContext context, int ms) =>
    DateFormat.yMd(Localizations.localeOf(context).toLanguageTag()).format(DateTime.fromMillisecondsSinceEpoch(ms));

/// The devices whose changes are not shown yet, each with how many and until when.
String heldBy(BuildContext context, HeldItem held) {
  final l = DocumentsLocalizations.of(context);
  return [for (final by in held.by) l.heldBy(by.name ?? l.aDevice, by.changes, _day(context, by.until))].join(', ');
}

/// What is said of a space above its documents.
String heldBack(BuildContext context, HeldItem held) =>
    DocumentsLocalizations.of(context).heldBack(held.changes, _day(context, held.until), heldBy(context, held));
