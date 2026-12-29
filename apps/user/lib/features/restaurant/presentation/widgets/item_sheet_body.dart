import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../reviews/data/rating_summary_dto.dart';
import '../../application/item_selection.dart';
import '../../data/menu_product_dto.dart';
import 'item_order_bar.dart';
import 'item_sheet_badge.dart';
import 'item_sheet_hero_gallery.dart';
import 'item_size_picker.dart';
import 'more_from_vendor_row.dart';
import 'option_group_card.dart';
import 'item_submission.dart';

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

class _ItemSheetBodyState extends State<ItemSheetBody> {
  late final ItemSelection _selection = ItemSelection(widget.product);
  bool _submitting = false;
  String? _errorMessage;

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    ItemSubmission outcome;
    try {
      outcome = await widget.onSubmit(context, _selection);
    } catch (_) {
      if (!mounted) return;
      outcome = ItemSubmission.failed(AppLocalizations.of(context).errorGeneric);
    }
    if (!mounted) return;
    if (outcome.closes) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _submitting = false;
      _errorMessage = outcome.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;

    final hasImages = widget.product.images.isNotEmpty;
    final sizeGroup = _selection.mergedSizeGroup;
    final rating = widget.vendorRating;
    final vendorName = widget.vendorName;
    final actions = widget.actions;
    final reviews = widget.reviews;

    final details = SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasImages)
            ItemSheetHeroGallery(urls: widget.product.images, actions: actions)
          else
            Padding(
              padding: EdgeInsets.fromLTRB(
                AmansiSpacing.m,
                MediaQuery.paddingOf(context).top + AmansiSpacing.s,
                AmansiSpacing.m,
                0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AmansiCircleButton(
                    icon: AmansiIcons.close,
                    diameter: 40,
                    iconSize: 20,
                    backgroundColor: AmansiColors.surfaceMuted,
                    iconColor: AmansiColors.textPrimary,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  ?actions,
                ],
              ),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AmansiSpacing.m,
              hasImages ? AmansiSpacing.xs : AmansiSpacing.m,
              AmansiSpacing.m,
              AmansiSpacing.l,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.product.name,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 1.2),
                ),
                const SizedBox(height: AmansiSpacing.xs),
                Text(
                  widget.product.price.format(localeName),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AmansiColors.danger),
                ),
                if (vendorName != null || rating != null) ...[
                  const SizedBox(height: AmansiSpacing.m - AmansiSpacing.xs),
                  Row(
                    children: [
                      if (vendorName != null)
                        Flexible(
                          child: ItemSheetBadge(
                            label: vendorName,
                            icon: widget.vendorLogoUrl == null ? AmansiIcons.restaurant : null,
                            imageUrl: widget.vendorLogoUrl,
                          ),
                        ),
                      if (vendorName != null && rating != null) const SizedBox(width: AmansiSpacing.s),
                      if (rating != null)
                        Flexible(
                          child: ItemSheetBadge(label: '${rating.average} (${rating.count})', icon: AmansiIcons.star),
                        ),
                    ],
                  ),
                ],
                if (widget.product.description != null) ...[
                  const SizedBox(height: AmansiSpacing.m),
                  Text(
                    widget.product.description!,
                    style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14, height: 1.5),
                  ),
                ],
                if (sizeGroup != null) ...[
                  const SizedBox(height: AmansiSpacing.l),
                  AmansiSectionCard(
                    child: ItemSizePicker(
                      group: sizeGroup,
                      selection: _selection,
                      localeName: localeName,
                      onSizeSelected: _submitting
                          ? null
                          : (option) => setState(() => _selection.toggle(sizeGroup, option.id)),
                    ),
                  ),
                ],
                for (final group in _selection.remainingOptionGroups) ...[
                  const SizedBox(height: AmansiSpacing.m),
                  OptionGroupCard(
                    group: group,
                    selection: _selection,
                    localeName: localeName,
                    onToggle: _submitting ? null : (option) => setState(() => _selection.toggle(group, option.id)),
                  ),
                ],
                ?reviews,
                if (widget.otherProducts.isNotEmpty) ...[
                  const SizedBox(height: AmansiSpacing.l),
                  MoreFromVendorRow(
                    products: widget.otherProducts,
                    localeName: localeName,
                    onProductTap: widget.onRelatedProductTap,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    return Column(
      mainAxisSize: widget.fillsPage ? MainAxisSize.max : MainAxisSize.min,
      children: [
        Flexible(fit: widget.fillsPage ? FlexFit.tight : FlexFit.loose, child: details),
        ItemOrderBar(
          selection: _selection,
          actionLabel: widget.actionLabel(l10n, _selection.total.format(localeName)),
          submitting: _submitting,
          errorMessage: _errorMessage,
          onIncrement: () => setState(_selection.incrementQuantity),
          onDecrement: () => setState(_selection.decrementQuantity),
          onSubmit: _submit,
        ),
      ],
    );
  }
}

typedef ItemSubmit = Future<ItemSubmission> Function(BuildContext context, ItemSelection selection);
