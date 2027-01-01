import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_links_provider.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../addresses/presentation/screens/address_list_screen.dart';
import '../../../feedback/presentation/screens/feedback_screen.dart';
import '../../../footprint/presentation/screens/footprint_screen.dart';
import '../../../invoices/presentation/screens/invoices_screen.dart';
import '../../../promotions/presentation/screens/my_coupons_screen.dart';
import '../../../referrals/presentation/screens/invite_friends_screen.dart';
import '../../../reviews/presentation/screens/my_reviews_screen.dart';
import '../../../support/presentation/screens/customer_support_screen.dart';
import '../../../tips/presentation/screens/tip_history_screen.dart';
import '../../../user_auth/presentation/guest/require_sign_in.dart';
import '../../../user_auth/presentation/providers/session_provider.dart';
import '../../../wishlist/presentation/screens/wishlist_screen.dart';
import '../actions/account_session_actions.dart';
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
            AmansiFeatureSection(
              title: l10n.myFeaturesTitle,
              tiles: [
                AmansiFeatureTile(
                  icon: AmansiIcons.notifications,
                  label: l10n.notificationSettingsTitle,
                  onTap: () => _openSignedIn(context, ref, const NotificationSettingsScreen()),
                ),
                AmansiFeatureTile(
                  icon: AmansiIcons.language,
                  label: l10n.languageScreenTitle,
                  onTap: () => pickLanguage(context, onChosen: ref.read(localeProvider.notifier).choose),
                ),
                AmansiFeatureTile(
                  icon: AmansiIcons.place,
                  label: l10n.myAddressesTitle,
                  onTap: () => _openSignedIn(context, ref, const AddressListScreen()),
                ),
                AmansiFeatureTile(
                  icon: AmansiIcons.history,
                  label: l10n.footprintTitle,
                  onTap: () => _openSignedIn(context, ref, const FootprintScreen()),
                ),
                AmansiFeatureTile(
                  icon: AmansiIcons.tip,
                  label: l10n.tipHistoryTitle,
                  onTap: () => _openSignedIn(context, ref, const TipHistoryScreen()),
                ),
                AmansiFeatureTile(
                  icon: AmansiIcons.review,
                  label: l10n.myReviewsTitle,
                  onTap: () => _openSignedIn(context, ref, const MyReviewsScreen()),
                ),
                AmansiFeatureTile(
                  icon: AmansiIcons.gift,
                  label: l10n.myCouponsTitle,
                  onTap: () => _openSignedIn(context, ref, const MyCouponsScreen()),
                ),
                AmansiFeatureTile(
                  icon: AmansiIcons.favorite,
                  label: l10n.wishlistTitle,
                  onTap: () => _openSignedIn(context, ref, const WishlistScreen()),
                ),
                AmansiFeatureTile(
                  icon: AmansiIcons.orders,
                  label: l10n.invoicesTitle,
                  onTap: () => _openSignedIn(context, ref, const InvoicesScreen()),
                ),
              ],
            ),
            const SizedBox(height: AmansiSpacing.m),
            AmansiFeatureSection(
              title: l10n.myServicesTitle,
              tiles: [
                AmansiFeatureTile(
                  icon: AmansiIcons.help,
                  label: l10n.helpFeedbackTitle,
                  onTap: () => _openSignedIn(context, ref, const FeedbackScreen()),
                ),
                AmansiFeatureTile(
                  icon: AmansiIcons.support,
                  label: l10n.customerSupportTitle,
                  onTap: () => _open(context, const CustomerSupportScreen()),
                ),
                AmansiFeatureTile(
                  icon: AmansiIcons.settings,
                  label: l10n.settingsTitle,
                  onTap: () => _open(context, const SettingsScreen()),
                ),
                if (signedIn)
                  AmansiFeatureTile(
                    icon: AmansiIcons.delete,
                    label: l10n.deleteAccountAction,
                    color: AmansiColors.danger,
                    onTap: () => confirmAndDeleteAccount(context, ref),
                  ),
              ],
            ),
            const SizedBox(height: AmansiSpacing.m),
            AmansiFeatureSection(
              title: l10n.recommendationsTitle,
              tiles: [
                AmansiFeatureTile(
                  icon: AmansiIcons.personAdd,
                  label: l10n.inviteTitle,
                  onTap: () => _openSignedIn(context, ref, const InviteFriendsScreen()),
                ),
                AmansiFeatureTile(
                  icon: AmansiIcons.storefront,
                  label: l10n.openShopTitle,
                  onTap: () => ref.read(appLinksProvider).openPage(context, '/apply/vendor'),
                ),
                AmansiFeatureTile(
                  icon: AmansiIcons.rider,
                  label: l10n.joinRiderTitle,
                  onTap: () => ref.read(appLinksProvider).openPage(context, '/apply/rider'),
                ),
                AmansiFeatureTile(
                  icon: AmansiIcons.partner,
                  label: l10n.partnerUpTitle,
                  onTap: () => ref.read(appLinksProvider).openPage(context, '/partner-up'),
                ),
              ],
            ),
            const SizedBox(height: AmansiSpacing.l),
            if (signedIn)
              SignOutButton(onSignOut: () => logOut(ref))
            else
              AmansiButton(label: l10n.signInOrCreateAccount, onPressed: () => requireSignIn(context, ref)),
            const SizedBox(height: AmansiSpacing.l),
          ],
        ),
      ),
    );
  }
}
