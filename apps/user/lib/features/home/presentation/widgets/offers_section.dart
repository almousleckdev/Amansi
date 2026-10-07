import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../promotions/application/featured_offer.dart';
import '../../../promotions/presentation/providers/active_promotions_provider.dart';
import '../../../restaurant/presentation/screens/restaurant_screen.dart';
import '../providers/nearby_storefront_list_provider.dart';

const _deepGreen = Color(0xFF0F2A26);
const _gold = Color(0xFFFACC15);

class OffersSection extends ConsumerWidget {
  const OffersSection({super.key, required this.onSeeAll});

  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final locations =
        ref.watch(nearbyStorefrontListProvider).valueOrNull ?? const [];
    final offers = ref.watch(nearbyOffersProvider).valueOrNull ?? const {};
    final featured = featuredOffers(l10n, locations, offers, localeName);
    if (featured.isEmpty) return const SizedBox.shrink();
    final first = featured.first;
    final others = featured.skip(1).toList();
    return Container(
      key: const Key('offers-section'),
      margin: const EdgeInsets.fromLTRB(
        AmansiSpacing.m,
        AmansiSpacing.m,
        AmansiSpacing.m,
        0,
      ),
      padding: const EdgeInsets.fromLTRB(
        AmansiSpacing.m - 4,
        AmansiSpacing.m,
        AmansiSpacing.m - 4,
        AmansiSpacing.m - 4,
      ),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AmansiColors.textPrimary.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(best: first, onSeeAll: onSeeAll),
          const SizedBox(height: AmansiSpacing.m - 4),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: others.isEmpty ? 1 : 10,
                  child: _FeaturedCard(offer: first),
                ),
                if (others.isNotEmpty) ...[
                  const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
                  Expanded(
                    flex: 13,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var index = 0; index < others.length; index++) ...[
                          if (index > 0)
                            const SizedBox(
                              height: AmansiSpacing.s + AmansiSpacing.xs,
                            ),
                          SizedBox(
                            height: 108,
                            child: _DealCard(offer: others[index]),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void _open(BuildContext context, FeaturedOffer offer) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => RestaurantScreen(locationId: offer.location.id),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.best, required this.onSeeAll});

  final FeaturedOffer best;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        const AmansiIcon(
          AmansiIcons.speed,
          color: AmansiColors.danger,
          size: 24,
        ),
        const SizedBox(width: 2),
        Flexible(
          flex: 2,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              l10n.offersSectionTitle.toUpperCase(),
              maxLines: 1,
              style: const TextStyle(
                color: AmansiColors.danger,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
        const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
        Expanded(
          flex: 3,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AmansiColors.danger.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AmansiColors.danger.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  best.code == null
                      ? best.label
                      : l10n.offersUseCode(best.code!),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AmansiColors.danger,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
        AmansiTappable(
          onTap: onSeeAll,
          child: Row(
            children: [
              Text(
                l10n.offersSectionMore,
                style: const TextStyle(
                  color: AmansiColors.textMuted,
                  fontSize: 14,
                ),
              ),
              const AmansiIcon(
                AmansiIcons.chevronRight,
                color: AmansiColors.textMuted,
                size: 18,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.offer});

  final FeaturedOffer offer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final logo =
        offer.location.businessLogoUrl ?? offer.location.businessCoverImageUrl;
    return AmansiTappable(
      onTap: () => _open(context, offer),
      child: Container(
        key: const Key('best-offer'),
        padding: const EdgeInsets.fromLTRB(
          AmansiSpacing.m - 4,
          AmansiSpacing.m - 4,
          AmansiSpacing.m - 4,
          AmansiSpacing.s + AmansiSpacing.xs,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AmansiColors.primarySoft,
              AmansiColors.primary,
              _deepGreen,
            ],
            stops: [0, 0.45, 1],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _gold,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                l10n.offersTopDeal,
                style: const TextStyle(
                  color: _deepGreen,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: AmansiSpacing.s),
            Text(
              offer.location.businessDisplayName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _gold,
                fontSize: 19,
                fontWeight: FontWeight.w800,
                height: 1.15,
              ),
            ),
            const SizedBox(height: AmansiSpacing.s),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                offer.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AmansiColors.surface,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Spacer(),
            Center(
              child: SizedBox(
                width: 84,
                height: 92,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.topCenter,
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _deepGreen,
                        border: Border.all(color: _gold, width: 2),
                      ),
                      child: ClipOval(
                        child: AmansiImageTile(url: logo, size: 74),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AmansiColors.danger,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AmansiColors.surface,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          l10n.openStatusLabel,
                          style: const TextStyle(
                            color: AmansiColors.surface,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(12),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const AmansiIcon(
                      AmansiIcons.restaurant,
                      color: _gold,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l10n.offersOrderNow,
                      style: const TextStyle(
                        color: AmansiColors.surface,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DealCard extends StatelessWidget {
  const _DealCard({required this.offer});

  final FeaturedOffer offer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final badge = offer.code != null
        ? l10n.offerChipCode(offer.code!)
        : _until(context, l10n, offer.until);
    return AmansiTappable(
      onTap: () => _open(context, offer),
      child: Container(
        key: Key('deal-${offer.location.id}-${offer.shortLabel}'),
        padding: const EdgeInsets.all(AmansiSpacing.s),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F9F8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AmansiColors.primary.withValues(alpha: 0.1),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 76,
              height: 76,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AmansiImageTile(
                        url:
                            offer.location.businessCoverImageUrl ??
                            offer.location.businessLogoUrl,
                        size: 76,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 70),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: const BoxDecoration(
                        color: AmansiColors.primary,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(12),
                          bottomRight: Radius.circular(8),
                        ),
                      ),
                      child: Text(
                        offer.location.businessDisplayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AmansiColors.surface,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    offer.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                      color: AmansiColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AmansiColors.danger.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        badge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AmansiColors.danger,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  const SizedBox(height: 2),
                  Text(
                    offer.shortLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AmansiColors.danger,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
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

  String? _until(BuildContext context, AppLocalizations l10n, DateTime? until) {
    if (until == null) return null;
    return l10n.offerEnds(
      MaterialLocalizations.of(context).formatShortDate(until.toLocal()),
    );
  }
}
