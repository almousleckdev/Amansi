import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/party_draft.dart';
import '../../data/booking_terms.dart';
import '../booking_error_message.dart';
import '../widgets/booking_note_card.dart';
import '../widgets/booking_occasion_section.dart';
import '../widgets/booking_phone_card.dart';
import '../widgets/extras_section.dart';
import '../widgets/party_moment_card.dart';

class PartyFormScreen extends ConsumerStatefulWidget {
  const PartyFormScreen({super.key, required this.locationId, required this.terms, required this.draft});

  final String locationId;
  final BookingTerms terms;
  final PartyDraft draft;

  @override
  ConsumerState<PartyFormScreen> createState() => _PartyFormScreenState();
}

class _PartyFormScreenState extends ConsumerState<PartyFormScreen> {
  late final PartyDraft _draft = widget.draft;
  late final _phone = TextEditingController(text: _draft.contactPhone);
  bool _sending = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _phone.addListener(() => _edit(() => _draft.contactPhone = _phone.text.trim()));
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _edit([VoidCallback? change]) => setState(() {
    change?.call();
    _errorMessage = null;
  });

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _errorMessage = null;
    });
    try {
      final today = operatingDay(ref.read(clockProvider)());
      await ref.read(partyRepositoryProvider).ask(_draft.toRequest(widget.locationId, today));
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _errorMessage = describeBookingError(context, error);
      });
    }
  }

  String? _missing(AppLocalizations l10n) {
    if (_draft.startsAt == null) return l10n.bookingMissingTime;
    return _draft.isReady ? null : l10n.bookingMissingPhone;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const gap = SizedBox(height: AmansiSpacing.m);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.partyFormTitle),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          PartyMomentCard(locationId: widget.locationId, terms: widget.terms, draft: _draft, onChanged: _edit),
          gap,
          BookingOccasionSection(
            occasion: _draft.occasion,
            onChanged: (occasion) => _edit(() => _draft.occasion = occasion),
          ),
          gap,
          ExtrasSection(locationId: widget.locationId, extras: _draft.extras, day: _draft.day, onChanged: _edit),
          BookingNoteCard(
            title: l10n.partyMessageTitle,
            hint: l10n.partyMessageHint,
            note: _draft.message,
            onChanged: (message) => _edit(() => _draft.message = message),
          ),
          gap,
          BookingPhoneCard(controller: _phone),
          gap,
          AmansiNote(icon: AmansiIcons.info, message: l10n.partyPromise),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        actionLabel: l10n.bookingSendAction,
        loading: _sending,
        onPressed: _draft.isReady ? _send : null,
        hint: _missing(l10n),
        errorText: _errorMessage,
      ),
    );
  }
}
