import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../addresses/presentation/screens/address_list_screen.dart';
import '../../../feedback/presentation/screens/feedback_screen.dart';
import '../../../invoices/presentation/screens/invoices_screen.dart';
import '../../../reviews/presentation/screens/my_reviews_screen.dart';
import '../../../wishlist/presentation/screens/wishlist_screen.dart';
import '../actions/account_session_actions.dart';
import '../providers/customer_profile_provider.dart';
import 'my_account_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  void _showComingSoon(BuildContext context) {
    showAmansiMessage(context, AppLocalizations.of(context).featureComingSoonMessage);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profileAsync = ref.watch(customerProfileProvider);

    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          children: [
            AmansiTappable(
              onTap: () => _open(context, const MyAccountScreen()),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.m),
                child: Row(
                  children: [
                    profileAsync.maybeWhen(
                      data: (profile) => AmansiAvatar(imageUrl: profile.avatarUrl, size: 56),
                      orElse: () => const AmansiAvatar(imageUrl: null, size: 56),
                    ),
                    const SizedBox(width: AmansiSpacing.m),
                    Expanded(
                      child: profileAsync.maybeWhen(
                        data: (profile) => Text(
                          profile.phoneNumber == null ? l10n.myAccountTitle : localDigitsOf(profile.phoneNumber),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        orElse: () => const ShimmerLine(width: 140),
                      ),
                    ),
                    AmansiIconButton(
                      icon: AmansiIcons.settings,
                      onPressed: () => _open(context, const SettingsScreen()),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AmansiSpacing.s),
            _ProfileSection(
              title: l10n.myFeaturesTitle,
              tiles: [
                _ProfileFeatureTile(
                  icon: AmansiIcons.place,
                  label: l10n.myAddressesTitle,
                  onTap: () => _open(context, const AddressListScreen()),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.history,
                  label: l10n.footprintTitle,
                  onTap: () => _showComingSoon(context),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.tip,
                  label: l10n.tipHistoryTitle,
                  onTap: () => _showComingSoon(context),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.review,
                  label: l10n.myReviewsTitle,
                  onTap: () => _open(context, const MyReviewsScreen()),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.favorite,
                  label: l10n.wishlistTitle,
                  onTap: () => _open(context, const WishlistScreen()),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.orders,
                  label: l10n.invoicesTitle,
                  onTap: () => _open(context, const InvoicesScreen()),
                ),
              ],
            ),
            const SizedBox(height: AmansiSpacing.m),
            _ProfileSection(
              title: l10n.myServicesTitle,
              tiles: [
                _ProfileFeatureTile(
                  icon: AmansiIcons.help,
                  label: l10n.helpFeedbackTitle,
                  onTap: () => _open(context, const FeedbackScreen()),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.support,
                  label: l10n.customerSupportTitle,
                  onTap: () => _showComingSoon(context),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.settings,
                  label: l10n.settingsTitle,
                  onTap: () => _open(context, const SettingsScreen()),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.delete,
                  label: l10n.deleteAccountAction,
                  color: AmansiColors.danger,
                  onTap: () => confirmAndDeleteAccount(context, ref),
                ),
              ],
            ),
            const SizedBox(height: AmansiSpacing.m),
            _ProfileSection(
              title: l10n.recommendationsTitle,
              tiles: [
                _ProfileFeatureTile(
                  icon: AmansiIcons.personAdd,
                  label: l10n.inviteTitle,
                  onTap: () => _showComingSoon(context),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.storefront,
                  label: l10n.openShopTitle,
                  onTap: () => _showComingSoon(context),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.rider,
                  label: l10n.joinRiderTitle,
                  onTap: () => _showComingSoon(context),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.partner,
                  label: l10n.partnerUpTitle,
                  onTap: () => _showComingSoon(context),
                ),
              ],
            ),
            const SizedBox(height: AmansiSpacing.l),
            AmansiButton(
              label: l10n.logOutAction,
              backgroundColor: AmansiColors.danger,
              foregroundColor: Colors.white,
              onPressed: () => confirmAndLogOut(context, ref),
            ),
            const SizedBox(height: AmansiSpacing.l),
          ],
        ),
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({required this.title, required this.tiles});

  final String title;
  final List<_ProfileFeatureTile> tiles;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: AmansiSpacing.m),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AmansiSpacing.m,
            childAspectRatio: 0.85,
            children: tiles,
          ),
        ],
      ),
    );
  }
}

class _ProfileFeatureTile extends StatelessWidget {
  const _ProfileFeatureTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AmansiColors.primary,
  });

  final AmansiIconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AmansiTappable(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AmansiIcon(icon, color: color, size: 26),
          const SizedBox(height: AmansiSpacing.xs),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: color == AmansiColors.primary ? null : color),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
