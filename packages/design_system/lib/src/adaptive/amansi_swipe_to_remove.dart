import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiSwipeToRemove extends StatelessWidget {
  const AmansiSwipeToRemove({
    super.key,
    required this.id,
    required this.label,
    required this.onRemove,
    required this.child,
    this.borderRadius = 16,
  });

  final Object id;
  final String label;
  final Future<bool> Function() onRemove;
  final Widget child;
  final double borderRadius;

  Widget _behind(AlignmentGeometry alignment) => Container(
    alignment: alignment,
    padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.l),
    decoration: BoxDecoration(color: AmansiColors.danger, borderRadius: BorderRadius.circular(borderRadius)),
    child: Text(
      label,
      style: const TextStyle(color: AmansiColors.surface, fontSize: 14, fontWeight: FontWeight.w600),
    ),
  );

  @override
  Widget build(BuildContext context) => Semantics(
    customSemanticsActions: {CustomSemanticsAction(label: label): onRemove},
    child: Dismissible(
      key: ValueKey(id),
      confirmDismiss: (_) => onRemove(),
      background: _behind(AlignmentDirectional.centerStart),
      secondaryBackground: _behind(AlignmentDirectional.centerEnd),
      child: child,
    ),
  );
}
