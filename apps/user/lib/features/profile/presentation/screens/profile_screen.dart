import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_links_provider.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../addresses/presentation/screens/address_list_screen.dart';
import '../../../booking/presentation/screens/my_bookings_screen.dart';
import '../../../feedback/presentation/screens/feedback_screen.dart';
import '../../../footprint/presentation/screens/footprint_screen.dart';
import '../../../invoices/presentation/screens/invoices_screen.dart';
import '../../../loyalty/presentation/screens/my_loyalty_screen.dart';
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
    final profile = ref.watch(customerProfileProvider).valueOrNull;

    return AmansiProfilePage(
      header: AmansiProfileHeader(
        imageUrl: profile?.avatarUrl,
        title: switch (profile) {
          _ when !signedIn => l10n.guestProfileTitle,
          null => null,
          final known when known.phoneNumber == null => l10n.myAccountTitle,
          final known => localDigitsOf(known.phoneNumber),
        },
        subtitle: signedIn
            ? null
            : Text(l10n.signInOrCreateAccount, style: const TextStyle(fontSize: 13, color: AmansiColors.primary)),
        trailing: AmansiIconButton(icon: AmansiIcons.settings, onPressed: () => _open(context, const SettingsScreen())),
        onTap: () => signedIn ? _open(context, const MyAccountScreen()) : requireSignIn(context, ref),
      ),
      sections: [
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
              icon: AmansiIcons.calendar,
              label: l10n.myBookingsTitle,
              onTap: () => _openSignedIn(context, ref, const MyBookingsScreen()),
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
              icon: AmansiIcons.loyalty,
              label: l10n.loyaltyTitle,
              onTap: () => _openSignedIn(context, ref, const MyLoyaltyScreen()),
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
      ],
      footer: signedIn
          ? SignOutButton(onSignOut: () => logOut(ref))
          : AmansiButton(label: l10n.signInOrCreateAccount, onPressed: () => requireSignIn(context, ref)),
    );
  }
}
