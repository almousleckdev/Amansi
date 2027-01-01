import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'amansi_content_dialog_frame.dart';
import 'amansi_platform.dart';

Future<void> showAmansiContentDialog({required BuildContext context, required WidgetBuilder builder}) {
  Widget framed(BuildContext dialogContext) => AmansiContentDialogFrame(child: builder(dialogContext));
  return isCupertinoPlatform(context)
      ? showCupertinoDialog<void>(context: context, barrierDismissible: true, builder: framed)
      : showDialog<void>(context: context, builder: framed);
}
