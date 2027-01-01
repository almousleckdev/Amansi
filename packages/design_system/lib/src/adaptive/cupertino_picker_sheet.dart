import 'package:flutter/cupertino.dart';

import '../tokens/amansi_spacing.dart';

class CupertinoPickerSheet extends StatelessWidget {
  const CupertinoPickerSheet({super.key, required this.doneLabel, required this.onDone, required this.child});

  static const _wheelHeight = 216.0;

  final String doneLabel;
  final VoidCallback onDone;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Align(
        alignment: Alignment.centerRight,
        child: CupertinoButton(
          padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m),
          onPressed: onDone,
          child: Text(doneLabel),
        ),
      ),
      SizedBox(height: _wheelHeight, child: child),
    ],
  );
}
