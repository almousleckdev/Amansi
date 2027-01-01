import 'package:flutter/widgets.dart';

class ScanFrame extends StatelessWidget {
  const ScanFrame({super.key, required this.size, required this.color});

  static const _cornerShare = 0.18;
  static const _stroke = 5.0;
  static const _radius = Radius.circular(18);

  final double size;
  final Color color;

  Widget _corner(Alignment alignment) {
    final side = BorderSide(color: color, width: _stroke);
    final isTop = alignment.y < 0;
    final isLeft = alignment.x < 0;
    return Align(
      alignment: alignment,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: size * _cornerShare,
        height: size * _cornerShare,
        decoration: BoxDecoration(
          border: Border(
            top: isTop ? side : BorderSide.none,
            bottom: isTop ? BorderSide.none : side,
            left: isLeft ? side : BorderSide.none,
            right: isLeft ? BorderSide.none : side,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: ClipRRect(
      borderRadius: const BorderRadius.all(_radius),
      child: Stack(
        children: [
          for (final corner in const [
            Alignment.topLeft,
            Alignment.topRight,
            Alignment.bottomLeft,
            Alignment.bottomRight,
          ])
            _corner(corner),
        ],
      ),
    ),
  );
}
