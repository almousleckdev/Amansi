import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../reviews/data/rating_summary_dto.dart';
import '../../data/menu_product_dto.dart';
import 'item_order_state.dart';
import 'item_sheet_hero_gallery.dart';
import 'item_submit.dart';
import 'item_summary_card.dart';
import 'more_from_vendor_row.dart';

class ItemSheetBody extends StatefulWidget {
  const ItemSheetBody({
    super.key,
    required this.product,
    required this.actionLabel,
    required this.onSubmit,
    this.vendorName,
    this.vendorLogoUrl,
    this.vendorRating,
    this.otherProducts = const [],
    this.onRelatedProductTap,
    this.actions,
    this.reviews,
    this.fillsPage = false,
  });

  final MenuProductDto product;
  final String Function(AppLocalizations l10n, String total) actionLabel;
  final ItemSubmit onSubmit;
  final String? vendorName;
  final String? vendorLogoUrl;
  final RatingSummaryDto? vendorRating;
  final List<MenuProductDto> otherProducts;
  final void Function(MenuProductDto product)? onRelatedProductTap;
  final Widget? actions;
  final Widget? reviews;
  final bool fillsPage;

  @override
  State<ItemSheetBody> createState() => _ItemSheetBodyState();
}

class _ItemSheetBodyState extends State<ItemSheetBody> with ItemOrderState {
  static const _cardOverlap = 28.0;

  @override
  MenuProductDto get product => widget.product;

  @override
  ItemSubmit get onSubmit => widget.onSubmit;

  Widget _buttonsWithoutPhoto(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      AmansiSpacing.m,
      MediaQuery.paddingOf(context).top + AmansiSpacing.s,
      AmansiSpacing.m,
      AmansiSpacing.m,
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AmansiCircleButton(
          icon: AmansiIcons.close,
          diameter: 40,
          iconSize: 20,
          backgroundColor: AmansiColors.surface,
          iconColor: AmansiColors.textPrimary,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        ?widget.actions,
      ],
    ),
  );

  Widget _cards(String localeName) => Padding(
    padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, 0, AmansiSpacing.m, AmansiSpacing.l),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AmansiSpacing.s + AmansiSpacing.xs,
      children: [
        ItemSummaryCard(
          product: product,
          localeName: localeName,
          vendorName: widget.vendorName,
          vendorLogoUrl: widget.vendorLogoUrl,
          vendorRating: widget.vendorRating,
        ),
        if (product.optionGroups.isNotEmpty)
          AmansiSectionCard(
            child: Column(spacing: AmansiSpacing.l, children: optionGroups(localeName)),
          ),
        ?widget.reviews,
        if (widget.otherProducts.isNotEmpty)
          AmansiSectionCard(
            child: MoreFromVendorRow(
              products: widget.otherProducts,
              localeName: localeName,
              onProductTap: widget.onRelatedProductTap,
            ),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final cards = _cards(localeName);
    final page = product.images.isEmpty
        ? Column(children: [_buttonsWithoutPhoto(context), cards])
        : Stack(
            children: [
              ItemSheetHeroGallery(urls: product.images, actions: widget.actions, coveredBelow: _cardOverlap),
              Padding(
                padding: EdgeInsets.only(top: ItemSheetHeroGallery.heightOf(context) - _cardOverlap),
                child: cards,
              ),
            ],
          );
    return Column(
      mainAxisSize: widget.fillsPage ? MainAxisSize.max : MainAxisSize.min,
      children: [
        Flexible(
          fit: widget.fillsPage ? FlexFit.tight : FlexFit.loose,
          child: ColoredBox(
            color: AmansiColors.surfaceMuted,
            child: SingleChildScrollView(child: page),
          ),
        ),
        orderBar(widget.actionLabel(l10n, selection.total.format(localeName))),
      ],
    );
  }
}
