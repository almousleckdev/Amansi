import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class ItemSheetHeroGallery extends StatelessWidget {
  const ItemSheetHeroGallery({super.key, required this.urls});

  static const _sheetRadius = Radius.circular(16);
  static const _widthRatio = 0.75;
  static const _minHeight = 240.0;
  static const _maxHeight = 360.0;

  final List<String> urls;

  @override
  Widget build(BuildContext context) {
    final height = (MediaQuery.sizeOf(context).width * _widthRatio).clamp(_minHeight, _maxHeight);
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: _sheetRadius),
      child: Stack(
        children: [
          AmansiImageGallery(urls: urls, height: height, borderRadius: 0),
          Positioned(
            top: AmansiSpacing.s + AmansiSpacing.xs,
            left: AmansiSpacing.s + AmansiSpacing.xs,
            child: AmansiCircleButton(
              icon: AmansiIcons.close,
              diameter: 40,
              iconSize: 20,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
        ],
      ),
    );
  }
}
