import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_action_runner.dart';
import '../../../core/providers/app_links_provider.dart';
import '../../../core/session/session_controller.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/business_status.dart';
import '../../money/presentation/screens/subscription_screen.dart';
import '../data/vendor_account.dart';
import '../data/vendor_permission.dart';
import 'business_status_notice.dart';
import 'vendor_account_provider.dart';
import 'widgets/delete_vendor_account_button.dart';

class BusinessStatusScreen extends ConsumerStatefulWidget {
  const BusinessStatusScreen({super.key, required this.account});

  final VendorAccount account;

  @override
  ConsumerState<BusinessStatusScreen> createState() => _BusinessStatusScreenState();
}

class _BusinessStatusScreenState extends ConsumerState<BusinessStatusScreen> with ApiActionRunner {
  Future<void> _check() async {
    final checked = await run(ref.read(vendorAccountProvider.notifier).refresh);
    if (!checked || !mounted) return;
    if (ref.read(vendorAccountProvider).valueOrNull?.status == BusinessStatus.pendingReview) {
      showAmansiMessage(context, AppLocalizations.of(context).stillWaitingMessage, tone: AmansiMessageTone.info);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiStatusLayout(
      onRefresh: _check,
      actions: [
        if (widget.account.status == BusinessStatus.pendingReview)
          AmansiButton(label: l10n.checkStatusAction, loading: busy, onPressed: _check),
        AmansiButton(
          label: l10n.contactAction,
          secondary: widget.account.status == BusinessStatus.pendingReview,
          onPressed: () => ref.read(appLinksProvider).openHelp(context, contactOnly: true),
        ),
        if (widget.account.status == BusinessStatus.suspended && widget.account.can(VendorPermission.financeRead))
          AmansiButton(
            label: l10n.openSubscriptionAction,
            secondary: true,
            onPressed: () =>
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SubscriptionScreen())),
          ),
        SignOutButton(onSignOut: ref.read(sessionProvider.notifier).signOut),
        if (widget.account.status != BusinessStatus.deleted) DeleteVendorAccountButton(account: widget.account),
      ],
      child: BusinessStatusNotice(account: widget.account),
    );
  }
}
