import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class ItemSheetHeroGallery extends StatefulWidget {
  const ItemSheetHeroGallery({super.key, required this.urls});

  static const _heightRatio = 0.85;
  static const _minHeight = 280.0;
  static const _maxHeight = 400.0;
  static const _lip = 20.0;
  static const pageViewKey = Key('item_sheet_hero_gallery_page_view');

  final List<String> urls;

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
    final height = (MediaQuery.sizeOf(context).width * ItemSheetHeroGallery._heightRatio).clamp(
      ItemSheetHeroGallery._minHeight,
      ItemSheetHeroGallery._maxHeight,
    );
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
                    itemBuilder: (_, index) => _HeroImage(url: widget.urls[index]),
                  )
                : _HeroImage(url: widget.urls.first),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: -1,
            child: SizedBox(
              height: ItemSheetHeroGallery._lip,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AmansiColors.surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(ItemSheetHeroGallery._lip)),
                ),
              ),
            ),
          ),
          if (_hasSeveral)
            Positioned(
              left: 0,
              right: 0,
              bottom: ItemSheetHeroGallery._lip + AmansiSpacing.s,
              child: _Dots(count: widget.urls.length, current: _page),
            ),
          Positioned(
            top: MediaQuery.paddingOf(context).top + AmansiSpacing.s,
            left: AmansiSpacing.s + AmansiSpacing.xs,
            child: _FloatingCircleButton(icon: AmansiIcons.close, onPressed: () => Navigator.of(context).maybePop()),
          ),
        ],
      ),
    );
  }
}

class _HeroImage extends StatelessWidget {
  const _HeroImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const ColoredBox(color: AmansiColors.surfaceMuted),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var index = 0; index < count; index++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: index == current ? 16 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: AmansiColors.surface.withValues(alpha: index == current ? 1 : 0.6),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}

class _FloatingCircleButton extends StatelessWidget {
  const _FloatingCircleButton({required this.icon, required this.onPressed});

  final AmansiIconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: AmansiCircleButton(
        icon: icon,
        diameter: 40,
        iconSize: 20,
        backgroundColor: AmansiColors.surface,
        iconColor: AmansiColors.textPrimary,
        onPressed: onPressed,
      ),
    );
  }
}
