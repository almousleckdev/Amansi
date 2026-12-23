import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiImageGallery extends StatefulWidget {
  const AmansiImageGallery({
    super.key,
    required this.urls,
    this.height = 220,
    this.borderRadius = 12,
    this.initialPage = 0,
    this.peek = false,
  });

  static const pageViewKey = Key('amansi_image_gallery_pages');
  static const dotsKey = Key('amansi_image_gallery_dots');
  static const peekViewportFraction = 0.86;

  final List<String> urls;
  final double height;
  final double borderRadius;
  final int initialPage;
  final bool peek;

  @override
  State<AmansiImageGallery> createState() => _AmansiImageGalleryState();
}

class _AmansiImageGalleryState extends State<AmansiImageGallery> {
  late int _page = widget.initialPage.clamp(0, widget.urls.isEmpty ? 0 : widget.urls.length - 1);
  late final PageController _controller = PageController(
    initialPage: _page,
    viewportFraction: widget.peek && widget.urls.length > 1 ? AmansiImageGallery.peekViewportFraction : 1.0,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _hasSeveral => widget.urls.length > 1;

  @override
  Widget build(BuildContext context) {
    if (widget.urls.isEmpty) return const SizedBox.shrink();
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              key: AmansiImageGallery.pageViewKey,
              controller: _controller,
              itemCount: widget.urls.length,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (_, index) => Image.network(
                widget.urls[index],
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const ColoredBox(color: AmansiColors.surfaceMuted),
              ),
            ),
            if (_hasSeveral) ...[
              Positioned(
                top: AmansiSpacing.s,
                right: AmansiSpacing.s,
                child: _CounterPill(text: '${_page + 1}/${widget.urls.length}'),
              ),
              Positioned(
                bottom: AmansiSpacing.s,
                left: 0,
                right: 0,
                child: _Dots(key: AmansiImageGallery.dotsKey, count: widget.urls.length, current: _page),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CounterPill extends StatelessWidget {
  const _CounterPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.s, vertical: AmansiSpacing.xs),
        child: Text(text, style: const TextStyle(color: AmansiColors.surface, fontSize: 12, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({super.key, required this.count, required this.current});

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
              color: index == current ? AmansiColors.surface : AmansiColors.surface.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}
