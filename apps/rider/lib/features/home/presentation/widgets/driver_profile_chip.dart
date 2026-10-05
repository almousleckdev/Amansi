import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../profile/presentation/providers/profile_provider.dart';

class DriverProfileChip extends ConsumerWidget {
  const DriverProfileChip({super.key, required this.onPressed});

  static const _avatarSize = 32.0;
  static const _height = 40.0;
  static const _maxNameWidth = 150.0;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).valueOrNull;
    final name = profile == null || profile.fullName.isEmpty ? null : profile.fullName;
    return AmansiTappable(
      onTap: onPressed,
      child: Container(
        height: _height,
        padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
        decoration: BoxDecoration(
          color: AmansiColors.surface,
          borderRadius: BorderRadius.circular(_height / 2),
          boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 8, offset: Offset(0, 2))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AmansiAvatar(
              imageUrl: profile?.profilePhotoUrl,
              size: _avatarSize,
              backgroundColor: AmansiColors.surfaceMuted,
            ),
            if (name != null) ...[
              const SizedBox(width: AmansiSpacing.s),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxNameWidth),
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AmansiColors.primary),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
