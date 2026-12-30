import 'package:flutter/widgets.dart';

class AmansiRowTrailing extends StatelessWidget {
  const AmansiRowTrailing({super.key, required this.child});

  static const _screenShare = 0.45;

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * _screenShare),
    child: child,
  );
}
