import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/application/dish_selection.dart';
import '../../../restaurant/data/restaurant_menu_dto.dart';
import '../../../restaurant/presentation/widgets/chosen_dishes_section.dart';
import '../../application/booking_draft.dart';
import '../booking_error_message.dart';
import '../widgets/booking_field_tag.dart';
import '../widgets/booking_moment_picker.dart';
import '../widgets/booking_occasion_section.dart';
import 'booking_dishes_screen.dart';

class BookingFormScreen extends ConsumerStatefulWidget {
  const BookingFormScreen({
    super.key,
    required this.locationId,
    required this.menu,
    required this.draft,
    this.existing,
  });

  final String locationId;
  final RestaurantMenuDto menu;
  final BookingDraft draft;
  final BookingDto? existing;

  @override
  ConsumerState<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends ConsumerState<BookingFormScreen> {
  late final BookingDraft _draft = widget.draft;
  late bool _choosingMoment = !_draft.hasAvailableSlot;
  late final TextEditingController _phone = TextEditingController(text: _draft.contactPhone);
  late final TextEditingController _note = TextEditingController(text: _draft.note);
  bool _sending = false;
  String? _errorMessage;

  bool get _editing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _phone.addListener(() => _edit(() => _draft.contactPhone = _phone.text.trim()));
  }

  @override
  void dispose() {
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  void _edit(VoidCallback change) => setState(() {
    change();
    _errorMessage = null;
  });

  Future<void> _chooseDishes() async {
    final chosen = await Navigator.of(context).push<DishSelection>(
      MaterialPageRoute<DishSelection>(
        builder: (_) => BookingDishesScreen(menu: widget.menu, selection: _draft.dishes),
      ),
    );
    if (chosen != null && mounted) _edit(() => _draft.dishes = chosen);
  }

  Future<void> _submit() async {
    setState(() {
      _sending = true;
      _errorMessage = null;
    });
    final repository = ref.read(bookingRepositoryProvider);
    try {
      if (_editing) {
        await repository.revise(widget.existing!.id, _draft.toDetails());
      } else {
        await repository.create(_draft.toRequest(widget.locationId));
      }
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _errorMessage = describeBookingError(context, error);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _errorMessage = AppLocalizations.of(context).errorGeneric;
      });
    }
  }

  String? _missing(AppLocalizations l10n) {
    if (_draft.slotNeedsCheck) return l10n.bookingCheckingAvailability;
    if (!_draft.hasAvailableSlot) return l10n.bookingMissingTime;
    if (!isValidLocalPhoneDigits(_draft.contactPhone)) return l10n.bookingMissingPhone;
    return null;
  }

  Widget _moment(AppLocalizations l10n) {
    final slot = _draft.slot;
    if (_choosingMoment || slot == null) {
      return BookingMomentPicker(
        locationId: widget.locationId,
        draft: _draft,
        excludingBookingId: widget.existing?.id,
        onChanged: () => _edit(() {}),
        onSlotChosen: () => setState(() => _choosingMoment = false),
      );
    }
    return AmansiSectionCard(
      child: BookingMomentRow(
        startsAt: slot.startsAt,
        details: [BookingStrings.of(context).guests(_draft.partySize), widget.menu.location.businessDisplayName],
        trailing: AmansiTextButton(
          label: l10n.bookingChangeAction,
          onPressed: () => setState(() => _choosingMoment = true),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: _editing ? l10n.editBookingTitle : l10n.bookingFormTitle),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          if (_editing && widget.existing!.status == BookingStatus.accepted)
            AmansiNote(
              icon: AmansiIcons.info,
              message: l10n.bookingEditNotice,
              margin: const EdgeInsets.only(bottom: AmansiSpacing.m),
            ),
          _moment(l10n),
          const SizedBox(height: AmansiSpacing.m),
          BookingOccasionSection(
            occasion: _draft.occasion,
            onChanged: (occasion) => _edit(() => _draft.occasion = occasion),
          ),
          const SizedBox(height: AmansiSpacing.m),
          ChosenDishesSection(
            title: l10n.bookingDishesTitle,
            subtitle: l10n.bookingDishesHint,
            dishes: _draft.dishes,
            onAdd: _chooseDishes,
            onRemove: (index) => _edit(() => _draft.dishes.removeAt(index)),
          ),
          const SizedBox(height: AmansiSpacing.m),
          AmansiSectionCard(
            title: l10n.bookingNoteLabel,
            trailing: const BookingFieldTag(isRequired: false),
            child: AmansiTextField(
              controller: _note,
              hintText: l10n.bookingNoteHint,
              dense: true,
              minLines: 2,
              maxLines: 4,
              maxLength: BookingDraft.maxNoteLength,
              onChanged: (value) => _edit(() => _draft.note = value),
            ),
          ),
          const SizedBox(height: AmansiSpacing.m),
          AmansiSectionCard(
            title: l10n.bookingPhoneLabel,
            trailing: const BookingFieldTag(isRequired: true),
            child: PhoneNumberField(controller: _phone, placeholder: l10n.bookingPhoneHint, showCountryCode: false),
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        actionLabel: _editing ? l10n.bookingSaveChangesAction : l10n.bookingSendAction,
        loading: _sending,
        onPressed: _draft.isReady ? _submit : null,
        hint: _missing(l10n),
        errorText: _errorMessage,
      ),
    );
  }
}
