import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class ReviewPhotoStrip extends StatelessWidget {
  const ReviewPhotoStrip({super.key, required this.urls});

  static const _thumbnailSize = 64.0;

  final List<String> urls;

  @override
  Widget build(BuildContext context) {
    if (urls.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: AmansiSpacing.s,
      runSpacing: AmansiSpacing.s,
      children: [
        for (final (index, url) in urls.indexed)
          AmansiTappable(
            onTap: () => showAmansiContentDialog(
              context: context,
              builder: (_) => AmansiImageGallery(urls: urls, height: 360, initialPage: index),
            ),
            child: AmansiImageTile(url: url, size: _thumbnailSize, borderRadius: 10),
          ),
      ],
    );
  }
}
