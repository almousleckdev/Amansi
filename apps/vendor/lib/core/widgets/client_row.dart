import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/link_opener_provider.dart';
import '../../l10n/generated/app_localizations.dart';

class ClientRow extends ConsumerWidget {
  const ClientRow({
    super.key,
    required this.name,
    required this.detail,
    this.avatarUrl,
    this.phone,
    this.contacts = const [],
  });

  final String? name;
  final String? avatarUrl;
  final String detail;
  final String? phone;
  final List<Widget> contacts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Row(
      spacing: AmansiSpacing.s,
      children: [
        AmansiAvatar(imageUrl: avatarUrl, size: 48, backgroundColor: AmansiColors.surfaceMuted),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name ?? l10n.unknownCustomer,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
              ),
              Text(detail, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
            ],
          ),
        ),
        if (phone case final phone?)
          AmansiContactButton(
            icon: AmansiIcons.phone,
            label: l10n.callCustomerAction,
            onPressed: () => unawaited(openLinkOrExplain(context, ref.read(linkOpenerProvider), phoneUri(phone))),
          ),
        ...contacts,
      ],
    );
  }
}
