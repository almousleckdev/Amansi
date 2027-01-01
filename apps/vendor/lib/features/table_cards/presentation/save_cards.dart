import 'dart:typed_data';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import 'providers/document_printer_provider.dart';

Future<void> saveCards(
  BuildContext context,
  WidgetRef ref, {
  required Future<Uint8List> document,
  required String name,
  required int pages,
}) async {
  final l10n = AppLocalizations.of(context);
  final printer = ref.read(documentPrinterProvider);
  var saved = false;
  try {
    saved = await printer.save(await document, name);
  } on Exception {
    saved = false;
  }
  if (!context.mounted) return;
  showAmansiMessage(
    context,
    saved ? l10n.codesSaved(pages) : l10n.codesNotSaved,
    tone: saved ? AmansiMessageTone.success : AmansiMessageTone.error,
  );
}
