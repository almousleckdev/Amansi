import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_platform.dart';

const _bannerDuration = Duration(seconds: 3);

void showAmansiMessage(BuildContext context, String message) {
  if (isCupertinoPlatform(context)) {
    _showBanner(context, message);
    return;
  }
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

void _showBanner(BuildContext context, String message) {
  final overlay = Overlay.of(context);
  late final OverlayEntry entry;
  entry = OverlayEntry(builder: (_) => _Banner(message: message));
  overlay.insert(entry);
  Timer(_bannerDuration, () {
    if (entry.mounted) entry.remove();
  });
}

class _Banner extends StatelessWidget {
  const _Banner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(AmansiSpacing.m),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: CupertinoColors.darkBackgroundGray,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s + AmansiSpacing.xs),
                child: DefaultTextStyle(
                  style: const TextStyle(color: CupertinoColors.white, fontSize: 14),
                  child: Text(message, textAlign: TextAlign.center),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
