import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ChatUnreadMark extends StatelessWidget {
  const ChatUnreadMark({super.key, required this.child});

  static const _size = 8.0;

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: AlignmentDirectional.centerEnd,
    children: [
      child,
      Padding(
        padding: const EdgeInsetsDirectional.only(end: AmansiSpacing.m),
        child: Container(
          width: _size,
          height: _size,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: AmansiColors.danger),
        ),
      ),
    ],
  );
}
