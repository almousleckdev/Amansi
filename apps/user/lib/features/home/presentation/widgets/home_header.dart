import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'chat_button.dart';
import 'notifications_button.dart';
import 'scan_invitation_button.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.locationLabel,
    required this.onLocationTap,
    required this.onChatTap,
    required this.onScanTap,
    required this.onNotificationsTap,
    required this.unreadCount,
    required this.chatUnreadCount,
    required this.onSearchTap,
  });

  static const _locationMaxWidth = 170.0;

  final Widget locationLabel;
  final VoidCallback onLocationTap;
  final VoidCallback onChatTap;
  final VoidCallback onScanTap;
  final VoidCallback onNotificationsTap;
  final int unreadCount;
  final int chatUnreadCount;
  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AmansiColors.primary, AmansiColors.primarySoft],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.xs, AmansiSpacing.m, AmansiSpacing.m),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: AmansiTappable(
                      onTap: onLocationTap,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
                        child: Row(
                          children: [
                            const AmansiIcon(AmansiIcons.locationOn, color: Colors.white, size: 20),
                            const SizedBox(width: AmansiSpacing.xs),
                            Flexible(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: _locationMaxWidth),
                                child: locationLabel,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const AmansiIcon(AmansiIcons.chevronRight, color: Colors.white, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AmansiSpacing.s),
                  NotificationsButton(
                    unreadCount: unreadCount,
                    onPressed: onNotificationsTap,
                    tooltip: l10n.notificationsTitle,
                  ),
                  const SizedBox(width: AmansiSpacing.s),
                  ScanInvitationButton(onPressed: onScanTap, tooltip: l10n.scanQrAction),
                  const SizedBox(width: AmansiSpacing.s),
                  ChatButton(unreadCount: chatUnreadCount, onPressed: onChatTap, tooltip: l10n.chatListAction),
                ],
              ),
              const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
              AmansiSearchBar(
                hintText: l10n.searchRestaurantHint,
                readOnly: true,
                backgroundColor: AmansiColors.surface,
                onTap: onSearchTap,
                actionLabel: l10n.searchAction,
                onAction: onSearchTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
