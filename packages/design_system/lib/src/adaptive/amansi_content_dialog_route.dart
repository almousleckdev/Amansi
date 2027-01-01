import 'package:flutter/material.dart';

import 'amansi_content_dialog_frame.dart';

class AmansiContentDialogRoute<T> extends RawDialogRoute<T> {
  AmansiContentDialogRoute({required WidgetBuilder builder})
    : super(
        pageBuilder: (context, _, _) => AmansiContentDialogFrame(child: Builder(builder: builder)),
      );

  @override
  String get barrierLabel => MaterialLocalizations.of(navigator!.context).modalBarrierDismissLabel;
}
