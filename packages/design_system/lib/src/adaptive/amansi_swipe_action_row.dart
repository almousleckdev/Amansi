import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'amansi_swipe_action.dart';
import 'amansi_swipe_action_button.dart';

class AmansiSwipeActionRow extends StatefulWidget {
  const AmansiSwipeActionRow({
    super.key,
    required this.child,
    required this.actions,
    this.actionWidth = 72,
    this.borderRadius = 16,
  });

  static const rowKey = Key('amansi_swipe_action_row');

  final Widget child;
  final List<AmansiSwipeAction> actions;
  final double actionWidth;
  final double borderRadius;

  @override
  State<AmansiSwipeActionRow> createState() => _AmansiSwipeActionRowState();
}

class _AmansiSwipeActionRowState extends State<AmansiSwipeActionRow> with SingleTickerProviderStateMixin {
  static const _settleDuration = Duration(milliseconds: 180);
  static const _openThreshold = 0.4;
  static const _flingVelocity = 300.0;

  late final AnimationController _openness = AnimationController(vsync: this, duration: _settleDuration);

  double get _revealWidth => widget.actionWidth * widget.actions.length;

  bool get _isOpen => _openness.value > 0;

  @override
  void dispose() {
    _openness.dispose();
    super.dispose();
  }

  void _drag(DragUpdateDetails details) {
    final delta = details.primaryDelta ?? 0;
    final towardsOpen = Directionality.of(context) == TextDirection.rtl ? delta : -delta;
    _openness.value = (_openness.value + towardsOpen / _revealWidth).clamp(0.0, 1.0);
  }

  void _release(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final opening = Directionality.of(context) == TextDirection.rtl
        ? velocity > _flingVelocity
        : velocity < -_flingVelocity;
    final closing = Directionality.of(context) == TextDirection.rtl
        ? velocity < -_flingVelocity
        : velocity > _flingVelocity;
    if (opening || (!closing && _openness.value > _openThreshold)) {
      _openness.animateTo(1);
    } else {
      _openness.animateBack(0);
    }
  }

  void _close() => _openness.animateBack(0);

  void _run(AmansiSwipeAction action) {
    _close();
    action.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      customSemanticsActions: {
        for (final action in widget.actions) CustomSemanticsAction(label: action.label): () => action.onPressed(),
      },
      child: ClipRRect(
        key: AmansiSwipeActionRow.rowKey,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragUpdate: _drag,
          onHorizontalDragEnd: _release,
          child: Stack(
            children: [
              Positioned.fill(
                child: Align(
                  alignment: rtl ? Alignment.centerLeft : Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final action in widget.actions)
                        AmansiSwipeActionButton(action: action, width: widget.actionWidth, onTap: () => _run(action)),
                    ],
                  ),
                ),
              ),
              AnimatedBuilder(
                animation: _openness,
                builder: (context, child) => Transform.translate(
                  offset: Offset((rtl ? 1 : -1) * _openness.value * _revealWidth, 0),
                  child: Stack(
                    children: [
                      child!,
                      if (_isOpen)
                        Positioned.fill(
                          child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: _close),
                        ),
                    ],
                  ),
                ),
                child: widget.child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
