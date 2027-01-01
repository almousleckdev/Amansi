import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../adaptive/amansi_refreshable_list.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiProfilePage extends StatelessWidget {
  const AmansiProfilePage({super.key, required Widget this.header, required this.sections, this.footer, this.onRefresh})
    : banner = null;

  const AmansiProfilePage.withBanner({
    super.key,
    required Widget this.banner,
    required this.sections,
    this.footer,
    this.onRefresh,
  }) : header = null;

  final Widget? header;
  final Widget? banner;
  final List<Widget> sections;
  final Widget? footer;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    const padding = EdgeInsets.all(AmansiSpacing.m);
    final children = [
      if (header case final header?) ...[header, const SizedBox(height: AmansiSpacing.s)],
      for (final (index, section) in sections.indexed) ...[
        if (index > 0) const SizedBox(height: AmansiSpacing.m),
        section,
      ],
      if (footer case final footer?) ...[
        const SizedBox(height: AmansiSpacing.l),
        footer,
        const SizedBox(height: AmansiSpacing.l),
      ],
    ];
    final refresh = onRefresh;
    final list = refresh == null
        ? ListView(padding: padding, children: children)
        : AmansiRefreshableList(onRefresh: refresh, padding: padding, children: children);
    final top = banner;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: top == null ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AmansiColors.surface,
        body: top == null
            ? SafeArea(child: list)
            : Column(
                children: [
                  top,
                  Expanded(child: list),
                ],
              ),
      ),
    );
  }
}
