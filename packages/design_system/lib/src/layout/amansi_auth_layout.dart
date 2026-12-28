import 'package:flutter/material.dart';

import '../adaptive/amansi_icon_button.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiAuthLayout extends StatelessWidget {
  const AmansiAuthLayout({
    super.key,
    required this.title,
    required this.children,
    this.description,
    this.footer,
  });

  static const _topBarHeight = 48.0;

  final String title;
  final String? description;
  final List<Widget> children;
  final Widget? footer;

  Widget _leave(BuildContext context) {
    final route = ModalRoute.of(context);
    final labels = MaterialLocalizations.of(context);
    final closes = route is PageRoute && route.fullscreenDialog;
    return AmansiIconButton(
      icon: closes ? AmansiIcons.close : AmansiIcons.back,
      tooltip: closes ? labels.closeButtonTooltip : labels.backButtonTooltip,
      color: AmansiColors.primary,
      size: 30,
      onPressed: () => Navigator.of(context).maybePop(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      body: SafeArea(
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: _topBarHeight,
                    child: Padding(
                      padding: const EdgeInsets.only(left: AmansiSpacing.s),
                      child: Navigator.of(context).canPop() ? _leave(context) : null,
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AmansiSpacing.l,
                        AmansiSpacing.l,
                        AmansiSpacing.l,
                        AmansiSpacing.xl,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              title,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                                height: 1.25,
                                color: AmansiColors.textPrimary,
                              ),
                            ),
                          ),
                          if (description != null) ...[
                            const SizedBox(height: AmansiSpacing.s),
                            Text(
                              description!,
                              style: const TextStyle(fontSize: 14, height: 1.4, color: AmansiColors.textMuted),
                            ),
                          ],
                          const SizedBox(height: AmansiSpacing.xl),
                          ...children,
                          if (footer != null) ...[
                            const SizedBox(height: AmansiSpacing.xl),
                            const Spacer(),
                            footer!,
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
