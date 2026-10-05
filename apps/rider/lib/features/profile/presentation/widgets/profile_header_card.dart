import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/driver_me_dto.dart';

class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({super.key, required this.profile});

  static const _avatarSize = 76.0;

  final DriverMeDto profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        AmansiAvatar(imageUrl: profile.profilePhotoUrl, size: _avatarSize, backgroundColor: AmansiColors.surfaceMuted),
        const SizedBox(width: AmansiSpacing.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.fullName.isEmpty ? profile.phoneNumber : profile.fullName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AmansiColors.primary),
              ),
              Row(
                children: [
                  const AmansiIcon(AmansiIcons.phone, size: 14, color: AmansiColors.textMuted),
                  const SizedBox(width: AmansiSpacing.xs),
                  Text(profile.phoneNumber, style: const TextStyle(color: AmansiColors.textMuted)),
                ],
              ),
              const SizedBox(height: AmansiSpacing.xs + 2),
              AmansiStatusPill(
                label: profile.isOnline ? l10n.statusOnline : l10n.statusOffline,
                tone: profile.isOnline ? AmansiStatusTone.positive : AmansiStatusTone.neutral,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
