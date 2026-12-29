import 'package:flutter/widgets.dart';

import 'amansi_count_badge.dart';

class AmansiBadged extends StatelessWidget {
  const AmansiBadged({super.key, required this.count, required this.child, this.badgeKey});

  static const _overhang = -4.0;

  final int count;
  final Widget child;
  final Key? badgeKey;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        if (count > 0)
          PositionedDirectional(
            top: _overhang,
            end: _overhang,
            child: IgnorePointer(
              child: AmansiCountBadge(key: badgeKey, count: count),
            ),
          ),
      ],
    );
  }
}
