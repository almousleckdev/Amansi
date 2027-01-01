import 'dart:math';
import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/data/restaurant_location.dart';
import '../../data/booking_readiness.dart';
import '../../data/booking_setup.dart';
import '../guest_booking_draft.dart';
import '../providers/booking_setup_provider.dart';
import '../providers/client_times_provider.dart';
import '../providers/operating_today_provider.dart';
import '../widgets/booking_setup_loader.dart';
import '../widgets/booking_wish_card.dart';
import '../widgets/free_times_card.dart';

class ClientViewScreen extends ConsumerStatefulWidget {
  const ClientViewScreen({super.key, required this.location});

  final RestaurantLocation location;

  @override
  ConsumerState<ClientViewScreen> createState() => _ClientViewScreenState();
}

class _ClientViewScreenState extends ConsumerState<ClientViewScreen> {
  late final _draft = GuestBookingDraft(day: ref.read(operatingTodayProvider));

  @override
  void initState() {
    super.initState();
    final largestParty = ref.read(bookingSetupProvider(widget.location.id)).valueOrNull?.settings.largestParty;
    if (largestParty != null) _draft.changeGuests(min(_draft.guests, largestParty));
  }

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Widget _choices(BookingSetup setup) => ListenableBuilder(
    listenable: _draft,
    builder: (_, _) => Column(
      spacing: AmansiSpacing.m,
      children: [
        BookingWishCard(draft: _draft, mostGuests: setup.settings.largestParty),
        FreeTimesCard(
          draft: _draft,
          times: clientTimesProvider((locationId: widget.location.id, day: _draft.day, guests: _draft.guests)),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => BookingSetupLoader(
    title: widget.location.name,
    locationId: widget.location.id,
    builder: (setup) => [
      MutedNote(AppLocalizations.of(context).customerViewNote),
      const SizedBox(height: AmansiSpacing.m),
      if (BookingReadiness.of(widget.location, setup) == BookingReadiness.open)
        _choices(setup)
      else
        AmansiSectionCard(child: Text(BookingStrings.of(context).notTakingBookings)),
    ],
  );
}
