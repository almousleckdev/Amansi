import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/widgets/save_scaffold.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/restaurant_location.dart';
import '../booking_seats_draft.dart';
import '../providers/locations_provider.dart';
import '../widgets/booking_seats_section.dart';

class BookingSeatsScreen extends ConsumerStatefulWidget {
  const BookingSeatsScreen({super.key, required this.location});

  final RestaurantLocation location;

  @override
  ConsumerState<BookingSeatsScreen> createState() => _BookingSeatsScreenState();
}

class _BookingSeatsScreenState extends ConsumerState<BookingSeatsScreen> with ApiActionRunner {
  late final _draft = BookingSeatsDraft(widget.location.bookingSeats);

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final saved = await run(
      () => ref.read(locationsProvider.notifier).changeBookingSeats(widget.location, _draft.seats!),
    );
    if (!saved || !mounted) return;
    showAmansiMessage(context, AppLocalizations.of(context).bookingSeatsSavedMessage, tone: AmansiMessageTone.success);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => SaveScaffold(
    title: AppLocalizations.of(context).bookingSeatsTitle,
    draft: _draft,
    saving: busy,
    onSave: _save,
    builder: (_) => [BookingSeatsSection(draft: _draft)],
  );
}
