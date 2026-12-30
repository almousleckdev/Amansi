import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../data/menu_product_dto.dart';
import 'empty_menu_message.dart';
import 'menu_section.dart';
import 'menu_section_block.dart';
import 'pinned_overlay_sliver.dart';

class RestaurantMenuSliver extends StatefulWidget {
  const RestaurantMenuSliver({
    super.key,
    required this.sections,
    required this.scrollController,
    required this.pinnedHeight,
    required this.onProductTap,
    this.productActionBuilder,
    this.quantitiesInCart = const {},
  });

  final List<MenuSection> sections;
  final ScrollController scrollController;
  final double pinnedHeight;
  final ValueChanged<MenuProductDto>? onProductTap;
  final Widget Function(MenuProductDto product)? productActionBuilder;
  final Map<String, int> quantitiesInCart;

  @override
  State<RestaurantMenuSliver> createState() => _RestaurantMenuSliverState();
}

class _RestaurantMenuSliverState extends State<RestaurantMenuSliver> {
  static const _titleSlack = 24.0;
  static const _bottomSpace = 96.0;
  static const _scrollDuration = Duration(milliseconds: 250);
  static const _railRevealDuration = Duration(milliseconds: 200);

  final Map<String, GlobalKey> _sectionKeys = {};
  final Map<String, GlobalKey> _railKeys = {};
  final ScrollController _railController = ScrollController();
  String? _selectedId;
  int _scrollTicket = 0;
  bool _scrollingToSection = false;
  bool _syncScheduled = false;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_followPage);
  }

  @override
  void didUpdateWidget(RestaurantMenuSliver oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController.removeListener(_followPage);
      widget.scrollController.addListener(_followPage);
    }
    final ids = widget.sections.map((section) => section.id).toSet();
    _sectionKeys.removeWhere((id, _) => !ids.contains(id));
    _railKeys.removeWhere((id, _) => !ids.contains(id));
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_followPage);
    _railController.dispose();
    super.dispose();
  }

  String? get _currentId {
    final selected = _selectedId;
    if (selected != null && widget.sections.any((section) => section.id == selected)) return selected;
    return widget.sections.isEmpty ? null : widget.sections.first.id;
  }

  GlobalKey _sectionKey(String id) => _sectionKeys.putIfAbsent(id, GlobalKey.new);

  GlobalKey _railKey(String id) => _railKeys.putIfAbsent(id, GlobalKey.new);

  double? _distanceBelowViewportTop(GlobalKey item) {
    final viewport = Scrollable.maybeOf(context)?.context.findRenderObject();
    final itemBox = item.currentContext?.findRenderObject();
    if (viewport is! RenderBox || itemBox is! RenderBox || !itemBox.attached) return null;
    return itemBox.localToGlobal(Offset.zero).dy - viewport.localToGlobal(Offset.zero).dy;
  }

  Future<void> _select(String id) async {
    setState(() => _selectedId = id);
    final controller = widget.scrollController;
    final distance = _distanceBelowViewportTop(_sectionKey(id));
    if (distance == null || !controller.hasClients) return;
    final ticket = ++_scrollTicket;
    _scrollingToSection = true;
    final target = (controller.offset + distance - widget.pinnedHeight).clamp(0.0, controller.position.maxScrollExtent);
    await controller.animateTo(target, duration: _scrollDuration, curve: Curves.easeOut);
    if (ticket == _scrollTicket) _scrollingToSection = false;
  }

  void _followPage() {
    if (_scrollingToSection || _syncScheduled) return;
    _syncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncScheduled = false;
      _syncSelectionWithPage();
    });
  }

  void _syncSelectionWithPage() {
    if (!mounted || _scrollingToSection || !widget.scrollController.hasClients) return;
    final id = _sectionAtTop(atEnd: widget.scrollController.position.extentAfter == 0);
    if (id == null || id == _selectedId) return;
    setState(() => _selectedId = id);
    _revealInRail(id);
  }

  String? _sectionAtTop({required bool atEnd}) {
    final sections = widget.sections;
    if (sections.isEmpty) return null;
    if (atEnd) return sections.last.id;
    var current = sections.first.id;
    for (final section in sections) {
      final distance = _distanceBelowViewportTop(_sectionKey(section.id));
      if (distance == null || distance > widget.pinnedHeight + _titleSlack) break;
      current = section.id;
    }
    return current;
  }

  void _revealInRail(String id) {
    if (!_railController.hasClients) return;
    final itemBox = _railKey(id).currentContext?.findRenderObject();
    final listBox = _railController.position.context.storageContext.findRenderObject();
    if (itemBox is! RenderBox || listBox is! RenderBox || !itemBox.attached) return;
    final itemTop = itemBox.localToGlobal(Offset.zero, ancestor: listBox).dy;
    final viewport = _railController.position.viewportDimension;
    final centered = _railController.offset + itemTop - (viewport - itemBox.size.height) / 2;
    _railController.animateTo(
      centered.clamp(0.0, _railController.position.maxScrollExtent),
      duration: _railRevealDuration,
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sections = widget.sections;
    if (sections.isEmpty) return const SliverToBoxAdapter(child: EmptyMenuMessage());
    final localeName = Localizations.localeOf(context).languageCode;
    final products = Padding(
      padding: const EdgeInsets.only(bottom: _bottomSpace),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final section in sections)
            MenuSectionBlock(
              key: _sectionKey(section.id),
              section: section,
              localeName: localeName,
              onProductTap: widget.onProductTap,
              productActionBuilder: widget.productActionBuilder,
              quantitiesInCart: widget.quantitiesInCart,
            ),
        ],
      ),
    );
    if (sections.length == 1) return SliverToBoxAdapter(child: products);
    return SliverCrossAxisGroup(
      slivers: [
        SliverConstrainedCrossAxis(
          maxExtent: AmansiCategoryRail.width,
          sliver: PinnedOverlaySliver(
            child: AmansiCategoryRail(
              entries: [
                for (final section in sections)
                  AmansiCategoryRailEntry(
                    id: section.id,
                    label: section.title,
                    count: section.countIn(widget.quantitiesInCart),
                  ),
              ],
              selectedId: _currentId,
              itemKeys: {for (final section in sections) section.id: _railKey(section.id)},
              controller: _railController,
              onSelected: _select,
            ),
          ),
        ),
        SliverLayoutBuilder(
          builder: (context, constraints) => SliverToBoxAdapter(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.viewportMainAxisExtent - widget.pinnedHeight),
              child: products,
            ),
          ),
        ),
      ],
    );
  }
}
