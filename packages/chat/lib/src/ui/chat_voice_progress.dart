import 'package:flutter/widgets.dart';

class ChatVoiceProgress extends StatelessWidget {
  const ChatVoiceProgress({super.key, required this.position, required this.length, required this.color});

  static const _thickness = 4.0;

  final Duration position;
  final Duration length;
  final Color color;

  double get _played =>
      length <= Duration.zero ? 0 : (position.inMilliseconds / length.inMilliseconds).clamp(0, 1).toDouble();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(_thickness / 2),
      child: ColoredBox(
        color: color.withValues(alpha: 0.25),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: FractionallySizedBox(
            widthFactor: _played,
            child: SizedBox(
              height: _thickness,
              child: ColoredBox(color: color),
            ),
          ),
        ),
      ),
    );
  }
}
