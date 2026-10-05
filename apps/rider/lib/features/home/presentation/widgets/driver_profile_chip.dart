import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../profile/presentation/providers/profile_provider.dart';

class DriverProfileChip extends ConsumerWidget {
  const DriverProfileChip({super.key, required this.onPressed});

  static const _size = 40.0;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).valueOrNull;
    return AmansiTappable(
      onTap: onPressed,
      child: AmansiAvatar(imageUrl: profile?.profilePhotoUrl, size: _size, backgroundColor: AmansiColors.surfaceMuted),
    );
  }
}
