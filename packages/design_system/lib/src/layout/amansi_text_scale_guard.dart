import 'package:flutter/widgets.dart';

class AmansiTextScaleGuard extends StatelessWidget {
  const AmansiTextScaleGuard({super.key, required this.child, this.maxScaleFactor = 1.1});

  final Widget child;
  final double maxScaleFactor;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        boldText: false,
        textScaler: media.textScaler.clamp(maxScaleFactor: maxScaleFactor),
      ),
      child: child,
    );
  }
}
