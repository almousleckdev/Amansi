import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_links_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../addresses/presentation/screens/address_list_screen.dart';
import '../../../feedback/presentation/screens/feedback_screen.dart';
import '../../../footprint/presentation/screens/footprint_screen.dart';
import '../../../invoices/presentation/screens/invoices_screen.dart';
import '../../../referrals/presentation/screens/invite_friends_screen.dart';
import '../../../reviews/presentation/screens/my_reviews_screen.dart';
import '../../../support/presentation/screens/customer_support_screen.dart';
import '../../../tips/presentation/screens/tip_history_screen.dart';
import '../../../user_auth/presentation/guest/require_sign_in.dart';
import '../../../user_auth/presentation/providers/session_provider.dart';
import '../../../wishlist/presentation/screens/wishlist_screen.dart';
import '../actions/account_session_actions.dart';
import '../actions/language_actions.dart';
import '../providers/customer_profile_provider.dart';
import 'my_account_screen.dart';
import 'notification_settings_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  Future<void> _openSignedIn(BuildContext context, WidgetRef ref, Widget screen) async {
    if (!await requireSignIn(context, ref)) return;
    if (context.mounted) _open(context, screen);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final signedIn = ref.watch(isSignedInProvider);
    final profileAsync = ref.watch(customerProfileProvider);

    return Scaffold(
      backgroundColor: AmansiColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          children: [
            AmansiTappable(
              onTap: () => signedIn ? _open(context, const MyAccountScreen()) : requireSignIn(context, ref),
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
                      child: !signedIn
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.guestProfileTitle,
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                                ),
                                Text(
                                  l10n.signInOrCreateAccount,
                                  style: const TextStyle(fontSize: 13, color: AmansiColors.primary),
                                ),
                              ],
                            )
                          : profileAsync.maybeWhen(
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
                  icon: AmansiIcons.notifications,
                  label: l10n.notificationSettingsTitle,
                  onTap: () => _openSignedIn(context, ref, const NotificationSettingsScreen()),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.language,
                  label: l10n.languageScreenTitle,
                  onTap: () => pickLanguage(context, ref),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.place,
                  label: l10n.myAddressesTitle,
                  onTap: () => _openSignedIn(context, ref, const AddressListScreen()),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.history,
                  label: l10n.footprintTitle,
                  onTap: () => _openSignedIn(context, ref, const FootprintScreen()),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.tip,
                  label: l10n.tipHistoryTitle,
                  onTap: () => _openSignedIn(context, ref, const TipHistoryScreen()),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.review,
                  label: l10n.myReviewsTitle,
                  onTap: () => _openSignedIn(context, ref, const MyReviewsScreen()),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.favorite,
                  label: l10n.wishlistTitle,
                  onTap: () => _openSignedIn(context, ref, const WishlistScreen()),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.orders,
                  label: l10n.invoicesTitle,
                  onTap: () => _openSignedIn(context, ref, const InvoicesScreen()),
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
                  onTap: () => _openSignedIn(context, ref, const FeedbackScreen()),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.support,
                  label: l10n.customerSupportTitle,
                  onTap: () => _open(context, const CustomerSupportScreen()),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.settings,
                  label: l10n.settingsTitle,
                  onTap: () => _open(context, const SettingsScreen()),
                ),
                if (signedIn)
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
                  onTap: () => _openSignedIn(context, ref, const InviteFriendsScreen()),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.storefront,
                  label: l10n.openShopTitle,
                  onTap: () => ref.read(appLinksProvider).openPage(context, '/apply/vendor'),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.rider,
                  label: l10n.joinRiderTitle,
                  onTap: () => ref.read(appLinksProvider).openPage(context, '/apply/rider'),
                ),
                _ProfileFeatureTile(
                  icon: AmansiIcons.partner,
                  label: l10n.partnerUpTitle,
                  onTap: () => ref.read(appLinksProvider).openPage(context, '/partner-up'),
                ),
              ],
            ),
            const SizedBox(height: AmansiSpacing.l),
            if (signedIn)
              AmansiButton(
                label: l10n.logOutAction,
                backgroundColor: AmansiColors.danger,
                foregroundColor: Colors.white,
                onPressed: () => confirmAndLogOut(context, ref),
              )
            else
              AmansiButton(label: l10n.signInOrCreateAccount, onPressed: () => requireSignIn(context, ref)),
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
      decoration: BoxDecoration(color: AmansiColors.surface, borderRadius: BorderRadius.circular(16)),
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
