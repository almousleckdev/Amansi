import 'package:flutter/widgets.dart';

import 'amansi_splash.dart';

class AmansiSplashGate extends StatefulWidget {
  const AmansiSplashGate({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  State<AmansiSplashGate> createState() => _AmansiSplashGateState();
}

class _AmansiSplashGateState extends State<AmansiSplashGate> with SingleTickerProviderStateMixin {
  static const _leavesFrom = 0.88;

  late final _controller = AnimationController(vsync: this, duration: AmansiSplash.duration);
  late final _leaving = ReverseAnimation(
    CurvedAnimation(
      parent: _controller,
      curve: const Interval(_leavesFrom, 1, curve: Curves.easeIn),
    ),
  );
  late bool _showing = widget.enabled;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status.isCompleted) setState(() => _showing = false);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_showing || _controller.value > 0 || _controller.isAnimating) return;
    final wholeWordAtOnce = MediaQuery.disableAnimationsOf(context);
    _controller.forward(
      from: wholeWordAtOnce ? AmansiSplash.writtenAt.inMilliseconds / AmansiSplash.duration.inMilliseconds : 0,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      ExcludeSemantics(
        excluding: _showing,
        child: AbsorbPointer(absorbing: _showing, child: widget.child),
      ),
      if (_showing)
        FadeTransition(
          opacity: _leaving,
          child: AmansiSplash(animation: _controller),
        ),
    ],
  );
}
