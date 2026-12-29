import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ApplicationProgressRow extends StatelessWidget {
  const ApplicationProgressRow({
    super.key,
    required this.number,
    required this.label,
    required this.state,
    this.last = false,
  });

  static const _markerSize = 28.0;
  static const _connectorHeight = 20.0;

  final int number;
  final String label;
  final AmansiProgressStepState state;
  final bool last;

  bool get _done => state == AmansiProgressStepState.done;

  bool get _pending => state == AmansiProgressStepState.pending;

  Widget _marker() => Container(
    width: _markerSize,
    height: _markerSize,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: _done ? AmansiColors.primary : AmansiColors.surface,
      border: Border.all(color: _pending ? AmansiColors.shimmerBase : AmansiColors.primary, width: 2),
    ),
    child: _done
        ? const AmansiIcon(AmansiIcons.check, color: AmansiColors.surface, size: 16)
        : Text(
            '$number',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _pending ? AmansiColors.textMuted : AmansiColors.primary,
            ),
          ),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _marker(),
            const SizedBox(width: AmansiSpacing.m),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: _pending ? FontWeight.w400 : FontWeight.w600,
                  color: _pending ? AmansiColors.textMuted : AmansiColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        if (!last)
          Container(
            width: 2,
            height: _connectorHeight,
            margin: const EdgeInsetsDirectional.only(start: _markerSize / 2 - 1),
            color: _done ? AmansiColors.primary : AmansiColors.shimmerBase,
          ),
      ],
    );
  }
}
