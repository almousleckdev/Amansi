import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RiderPage extends StatelessWidget {
  const RiderPage({
    super.key,
    required this.title,
    required this.body,
    this.showBack = false,
    this.trailing,
    this.bodyColor = AmansiColors.surface,
  });

  static const _sheetRadius = 24.0;

  final String title;
  final Widget body;
  final bool showBack;
  final Widget? trailing;
  final Color bodyColor;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AmansiColors.primary,
        body: Column(
          children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  showBack ? AmansiSpacing.xs : AmansiSpacing.l,
                  AmansiSpacing.s,
                  AmansiSpacing.m,
                  AmansiSpacing.m,
                ),
                child: Row(
                  children: [
                    if (showBack) AmansiBackButton(iconColor: AmansiColors.surface),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AmansiColors.surface, fontSize: 20, fontWeight: FontWeight.w800),
                      ),
                    ),
                    ?trailing,
                  ],
                ),
              ),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(_sheetRadius)),
                child: ColoredBox(color: bodyColor, child: body),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
