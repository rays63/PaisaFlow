import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';
import '../../widgets/pf.dart';

/// Asks for a locked statement's password.
///
/// The password opens the file and nothing else: it isn't saved, and it
/// never leaves the phone. Null when the user backs out, which skips the
/// file rather than failing the whole import.
Future<String?> askStatementPassword(
  BuildContext context, {
  required String fileName,
  required bool wrongPassword,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) =>
        _PasswordDialog(fileName: fileName, wrongPassword: wrongPassword),
  );
}

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog({required this.fileName, required this.wrongPassword});

  final String fileName;
  final bool wrongPassword;

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.pdfPasswordTitle, style: pfText(19, weight: w900)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.wrongPassword
                ? l.pdfPasswordWrong
                : l.pdfPasswordBody(widget.fileName),
            style: pfText(
              14,
              weight: w700,
              color: widget.wrongPassword ? c.cashOut : c.sub,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            autofocus: true,
            obscureText: true,
            enableSuggestions: false,
            autocorrect: false,
            onSubmitted: (value) => Navigator.pop(context, value),
            style: pfText(17, color: c.ink),
            decoration: InputDecoration(
              hintText: l.pdfPasswordHint,
              hintStyle: pfText(17, color: c.mute),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lock_outline, size: 15, color: c.sub),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.pdfPasswordNote,
                  style: pfText(12.5, weight: w700, color: c.sub, height: 1.4),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel, style: pfText(14, color: c.sub)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, controller.text),
          child: Text(l.pdfPasswordOpen, style: pfText(14, color: c.cashIn)),
        ),
      ],
    );
  }
}
