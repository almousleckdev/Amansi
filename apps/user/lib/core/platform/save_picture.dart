import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/external_actions_provider.dart';
import 'widget_picture.dart';

Future<void> savePicture(
  BuildContext context,
  WidgetRef ref, {
  required GlobalKey of,
  required String fileName,
  required String savedMessage,
  required String failedMessage,
}) async {
  final actions = ref.read(externalActionsProvider);
  final bytes = await pictureOf(of);
  final saved = bytes != null && await actions.saveImage(bytes: bytes, fileName: fileName);
  if (!context.mounted) return;
  showAmansiMessage(
    context,
    saved ? savedMessage : failedMessage,
    tone: saved ? AmansiMessageTone.success : AmansiMessageTone.error,
  );
}
