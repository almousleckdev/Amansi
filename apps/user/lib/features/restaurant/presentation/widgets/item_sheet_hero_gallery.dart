import 'dart:math' as math;

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'floating_circle_button.dart';
import 'item_hero_image.dart';
import 'photo_counter.dart';

class ItemSheetHeroGallery extends StatefulWidget {
  const ItemSheetHeroGallery({super.key, required this.urls, this.actions, this.coveredBelow = 0});

  static const _heightRatio = 1.05;
  static const _minHeight = 320.0;
  static const _maxHeight = 480.0;
  static const _largestShareOfScreen = 0.55;
  static const pageViewKey = Key('item_sheet_hero_gallery_page_view');

  final List<String> urls;
  final Widget? actions;
  final double coveredBelow;

  static double heightOf(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final wanted = (screen.width * _heightRatio).clamp(_minHeight, _maxHeight);
    return math.min(wanted, screen.height * _largestShareOfScreen);
  }

  @override
  State<ItemSheetHeroGallery> createState() => _ItemSheetHeroGalleryState();
}

class _ItemSheetHeroGalleryState extends State<ItemSheetHeroGallery> {
  int _page = 0;
  late final PageController _controller = PageController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _hasSeveral => widget.urls.length > 1;

  @override
  Widget build(BuildContext context) {
    final actions = widget.actions;
    final height = ItemSheetHeroGallery.heightOf(context);
    return ColoredBox(
      color: AmansiColors.surface,
      child: Stack(
        children: [
          SizedBox(
            height: height,
            width: double.infinity,
            child: _hasSeveral
                ? PageView.builder(
                    key: ItemSheetHeroGallery.pageViewKey,
                    controller: _controller,
                    itemCount: widget.urls.length,
                    onPageChanged: (page) => setState(() => _page = page),
                    itemBuilder: (_, index) => ItemHeroImage(url: widget.urls[index]),
                  )
                : ItemHeroImage(url: widget.urls.first),
          ),
          if (_hasSeveral)
            Positioned(
              right: AmansiSpacing.m,
              bottom: widget.coveredBelow + AmansiSpacing.s + AmansiSpacing.xs,
              child: PhotoCounter(current: _page + 1, total: widget.urls.length),
            ),
          Positioned(
            top: MediaQuery.paddingOf(context).top + AmansiSpacing.s,
            left: AmansiSpacing.s + AmansiSpacing.xs,
            child: FloatingCircleButton(icon: AmansiIcons.close, onPressed: () => Navigator.of(context).maybePop()),
          ),
          if (actions != null)
            Positioned(
              top: MediaQuery.paddingOf(context).top + AmansiSpacing.s,
              right: AmansiSpacing.s + AmansiSpacing.xs,
              child: actions,
            ),
        ],
      ),
    );
  }
}
