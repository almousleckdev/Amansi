import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/shell_banner.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../open_table_visit.dart';
import '../providers/open_table_visits_provider.dart';

class OpenTableBanner extends ConsumerWidget {
  const OpenTableBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visit = ref.watch(openTableVisitsProvider).valueOrNull?.firstOrNull;
    if (visit == null) return const SizedBox.shrink();
    return ShellBanner(
      logoUrl: visit.restaurant.logoUrl,
      title: AppLocalizations.of(context).tableNumber(visit.tableNumber),
      subtitle: visit.restaurant.businessName,
      onTap: () => openTableVisit(context, visit.id),
    );
  }
}
