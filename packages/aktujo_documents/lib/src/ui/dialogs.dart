// SPDX-License-Identifier: MIT
import 'package:kernoid_l10n/l10n/app_localizations.dart';
import 'package:kernoid_ui/ui.dart';

import '../l10n/documents_localizations.dart';

/// Asks for a line of text and returns it – also an empty one, unlike the kit's `askText` –, none if cancelled.
Future<String?> askLine(
  BuildContext context, {
  required String title,
  String? label,
  String initial = '',
  String? hint,
  required String action,
}) => showKDialog<String>(
  context,
  builder: (_) => _AskLine(title: title, label: label, initial: initial, hint: hint, action: action),
);

class _AskLine extends StatefulWidget {
  const _AskLine({required this.title, this.label, required this.initial, this.hint, required this.action});

  final String title;
  final String? label;
  final String initial;
  final String? hint;
  final String action;

  @override
  State<_AskLine> createState() => _AskLineState();
}

class _AskLineState extends State<_AskLine> {
  late final _text = TextEditingController(text: widget.initial)
    ..selection = TextSelection(baseOffset: 0, extentOffset: widget.initial.length);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _done() => Navigator.of(context).pop(_text.text.trim());

  @override
  Widget build(BuildContext context) => KDialog(
    title: widget.title,
    width: 400,
    content: KTextField(
      key: const ValueKey('ask-line'),
      controller: _text,
      autofocus: true,
      label: widget.label,
      hint: widget.hint,
      onSubmitted: (_) => _done(),
    ),
    actions: [
      KButton(
        label: AppLocalizations.of(context).cancel,
        tone: KTone.quiet,
        onPressed: () => Navigator.of(context).pop(),
      ),
      KButton(key: const ValueKey('ask-done'), label: widget.action, tone: KTone.primary, onPressed: _done),
    ],
  );
}

/// The name of a type of field, as people read it.
String typeLabel(DocumentsLocalizations l, String type) => switch (type) {
  'date' => l.fieldTypeDate,
  'money' => l.fieldTypeMoney,
  'number' => l.fieldTypeNumber,
  'flag' => l.fieldTypeFlag,
  _ => l.fieldTypeText,
};

/// How a value of a type is typed.
String? typeHint(DocumentsLocalizations l, String type) => switch (type) {
  'date' => l.hintDate,
  'money' => l.hintMoney,
  'number' => l.hintNumber,
  'flag' => l.hintFlag,
  _ => null,
};
