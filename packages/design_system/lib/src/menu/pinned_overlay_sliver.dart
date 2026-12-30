import 'package:flutter/widgets.dart';
import 'render_pinned_overlay_sliver.dart';

class PinnedOverlaySliver extends SingleChildRenderObjectWidget {
  const PinnedOverlaySliver({super.key, required Widget super.child});

  @override
  RenderPinnedOverlaySliver createRenderObject(BuildContext context) => RenderPinnedOverlaySliver();
}
