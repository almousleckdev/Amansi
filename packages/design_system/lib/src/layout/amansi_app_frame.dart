import 'package:flutter/widgets.dart';

import '../branding/amansi_splash_gate.dart';
import 'amansi_system_bar_inset.dart';
import 'amansi_text_scale_guard.dart';

class AmansiAppFrame extends StatelessWidget {
  const AmansiAppFrame({super.key, required this.child, this.overlay, this.showsSplash = true});

  final Widget? child;
  final Widget Function(Widget child)? overlay;
  final bool showsSplash;

  @override
  Widget build(BuildContext context) {
    final framed = AmansiSplashGate(
      enabled: showsSplash,
      child: AmansiSystemBarInset(child: child ?? const SizedBox.shrink()),
    );
    return AmansiTextScaleGuard(child: overlay?.call(framed) ?? framed);
  }
}
