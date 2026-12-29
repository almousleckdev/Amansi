import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class RestaurantTopBar extends StatelessWidget {
  const RestaurantTopBar({super.key, required this.scrollController, this.title, this.actionsBuilder});

  static const _barHeight = 56.0;
  static const _fadeStart = 50.0;
  static const _fadeEnd = 120.0;

  static double heightOf(BuildContext context) => MediaQuery.paddingOf(context).top + _barHeight;

  final ScrollController scrollController;
  final String? title;
  final Widget Function({required bool onLight})? actionsBuilder;

  double get _collapsed {
    if (!scrollController.hasClients) return 0;
    return ((scrollController.offset - _fadeStart) / (_fadeEnd - _fadeStart)).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: scrollController,
      builder: (context, _) {
        final collapsed = _collapsed;
        final onLight = collapsed > 0.5;
        return Container(
          height: heightOf(context),
          color: AmansiColors.surface.withValues(alpha: collapsed),
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top,
            left: AmansiSpacing.s,
            right: AmansiSpacing.s,
          ),
          child: Row(
            children: [
              AmansiBackButton(
                backgroundColor: onLight ? AmansiColors.surfaceMuted : Colors.black45,
                iconColor: onLight ? AmansiColors.textPrimary : AmansiColors.surface,
              ),
              const SizedBox(width: AmansiSpacing.s),
              Expanded(
                child: onLight && title != null
                    ? Text(
                        title!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AmansiColors.textPrimary.withValues(alpha: collapsed),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(width: AmansiSpacing.s),
              ?actionsBuilder?.call(onLight: onLight),
            ],
          ),
        );
      },
    );
  }
}
