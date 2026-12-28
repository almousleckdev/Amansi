import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_foreground_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/missed_offer_controller.dart';

class MissedOfferToast extends ConsumerStatefulWidget {
  const MissedOfferToast({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<MissedOfferToast> createState() => _MissedOfferToastState();
}

class _MissedOfferToastState extends ConsumerState<MissedOfferToast> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _announce);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _announce() {
    if (!mounted || ref.read(missedOfferProvider) == null || !ref.read(appInForegroundProvider)()) return;
    ref.read(missedOfferProvider.notifier).announced();
    showAmansiMessage(
      context,
      AppLocalizations.of(context).offerMissedMessage,
      icon: AmansiIcons.time,
      tone: AmansiMessageTone.warning,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(missedOfferProvider, (_, missed) {
      if (missed != null) _announce();
    });
    return widget.child;
  }
}
