import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/external_actions_provider.dart';
import 'widget_picture.dart';

Future<void> sharePicture(
  WidgetRef ref, {
  required GlobalKey of,
  required String fileName,
  required String text,
}) async {
  final actions = ref.read(externalActionsProvider);
  final bytes = await pictureOf(of);
  if (bytes == null) {
    await actions.share(text);
    return;
  }
  await actions.shareImage(bytes: bytes, fileName: fileName, text: text);
}
