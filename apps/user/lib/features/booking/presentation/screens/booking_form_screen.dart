import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/time/operating_time.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/data/restaurant_menu_dto.dart';
import '../../application/booking_draft.dart';
import '../../data/booking_status.dart';
import '../../data/booking_dto.dart';
import '../../data/slot_dto.dart';
import '../booking_error_message.dart';
import '../providers/booking_providers.dart';
import '../widgets/booking_dishes_section.dart';
import '../widgets/booking_field_tag.dart';
import '../widgets/booking_guests_section.dart';
import '../widgets/booking_restaurant_card.dart';
import '../widgets/booking_occasion_section.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../widgets/booking_when_section.dart';
import '../widgets/dish_picker_sheet.dart';

class BookingFormScreen extends ConsumerStatefulWidget {
  const BookingFormScreen({
    super.key,
    required this.locationId,
    required this.menu,
    required this.initialPhone,
    this.existing,
  });

  final String locationId;
  final RestaurantMenuDto menu;
  final String initialPhone;
  final BookingDto? existing;

  @override
  ConsumerState<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends ConsumerState<BookingFormScreen> {
  late final BookingDraft _draft = widget.existing == null
      ? BookingDraft(contactPhone: widget.initialPhone)
      : BookingDraft.fromBooking(widget.existing!);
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

  DateTime get _today {
    final now = operatingTime(DateTime.now());
    return DateTime(now.year, now.month, now.day);
  }

  void _edit(VoidCallback change) => setState(() {
    change();
    _errorMessage = null;
  });

  SlotsQuery? get _slotsQuery {
    final day = _draft.date;
    if (day == null) return null;
    return (
      locationId: widget.locationId,
      day: day,
      partySize: _draft.partySize,
      excludingBookingId: widget.existing?.id,
    );
  }

  void _settleSlotCheck(AsyncValue<List<SlotDto>> slots) {
    if (!_draft.slotNeedsCheck) return;
    slots.whenOrNull(
      data: (offered) => _afterFrame(() => _draft.confirmSlotAgainst(offered)),
      error: (_, _) => _afterFrame(_draft.skipSlotCheck),
    );
  }

  void _afterFrame(VoidCallback change) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _draft.slotNeedsCheck) setState(change);
    });
  }

  void _changeGuests(int guests) => _edit(() => _draft.changePartySize(guests));

  Future<void> _pickDate() async {
    final picked = await showAmansiDatePicker(
      context: context,
      initialDate: _draft.date ?? _today,
      firstDate: _today,
      lastDate: _today.add(const Duration(days: BookingDraft.maxDaysAhead)),
      doneLabel: AppLocalizations.of(context).bookingDoneAction,
    );
    if (picked != null) _edit(() => _draft.changeDate(picked));
  }

  Future<void> _addDish() async {
    final dish = await pickBookingDish(context, widget.menu, AppLocalizations.of(context).bookingAddDishAction);
    if (dish != null && mounted) _edit(() => _draft.addDish(dish));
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

  String? _summary(String localeName, AppLocalizations l10n) {
    final day = _draft.date;
    final slot = _draft.slot;
    if (!_draft.isReady || day == null || slot == null) return null;
    return [
      DateFormat.MMMEd(localeName).format(day),
      formatOperatingTime(slot.startsAt),
      l10n.bookingGuestsCount(_draft.partySize),
    ].join(' · ');
  }

  String? _missing(AppLocalizations l10n) {
    if (_draft.date == null) return l10n.bookingMissingDate;
    if (_draft.slotNeedsCheck) return l10n.bookingCheckingAvailability;
    if (!_draft.hasAvailableSlot) return l10n.bookingMissingTime;
    if (!isValidLocalPhoneDigits(_draft.contactPhone)) return l10n.bookingMissingPhone;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final slotsQuery = _slotsQuery;
    if (slotsQuery != null && _draft.slotNeedsCheck) {
      _settleSlotCheck(ref.watch(bookingSlotsProvider(slotsQuery)));
    }
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: _editing ? l10n.editBookingTitle : l10n.newBookingTitle),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AmansiSpacing.m),
              children: [
                if (_editing && widget.existing!.status == BookingStatus.accepted) ...[
                  _EditNotice(message: l10n.bookingEditNotice),
                  const SizedBox(height: AmansiSpacing.m),
                ],
                BookingRestaurantCard(location: widget.menu.location),
                const SizedBox(height: AmansiSpacing.m),
                BookingGuestsSection(partySize: _draft.partySize, onChanged: _changeGuests),
                const SizedBox(height: AmansiSpacing.m),
                BookingWhenSection(
                  locationId: widget.locationId,
                  draft: _draft,
                  excludingBookingId: widget.existing?.id,
                  onPickDate: _pickDate,
                  onChooseSlot: (slot) => _edit(() => _draft.chooseSlot(slot)),
                ),
                const SizedBox(height: AmansiSpacing.m),
                BookingOccasionSection(
                  occasion: _draft.occasion,
                  onChanged: (occasion) => _edit(() => _draft.occasion = occasion),
                ),
                const SizedBox(height: AmansiSpacing.m),
                BookingDishesSection(
                  dishes: _draft.dishes,
                  onAdd: _addDish,
                  onRemove: (index) => _edit(() => _draft.removeDish(index)),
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
                  child: PhoneNumberField(
                    controller: _phone,
                    placeholder: l10n.bookingPhoneHint,
                    showCountryCode: false,
                  ),
                ),
                const SizedBox(height: AmansiSpacing.m),
              ],
            ),
          ),
          BottomActionBar(
            actionLabel: _editing ? l10n.bookingSaveChangesAction : l10n.bookingSendAction,
            loading: _sending,
            onPressed: _draft.isReady ? _submit : null,
            summary: _summary(localeName, l10n),
            hint: _missing(l10n),
            errorText: _errorMessage,
          ),
        ],
      ),
    );
  }
}

class _EditNotice extends StatelessWidget {
  const _EditNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AmansiIcon(AmansiIcons.info, color: AmansiColors.primary, size: 20),
          const SizedBox(width: AmansiSpacing.s),
          Expanded(
            child: Text(message, style: const TextStyle(color: AmansiColors.primary, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
