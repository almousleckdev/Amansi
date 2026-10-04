import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/time/operating_time.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/data/restaurant_menu_dto.dart';
import '../../../restaurant/presentation/widgets/item_sheet_body.dart';
import '../../../restaurant/presentation/widgets/menu_product_tile.dart';
import '../../application/booking_draft.dart';
import '../../data/booking_dtos.dart';
import '../booking_error_message.dart';
import '../occasion_label.dart';
import '../providers/booking_providers.dart';

class BookingForm extends ConsumerStatefulWidget {
  const BookingForm({
    super.key,
    required this.locationId,
    required this.menu,
    required this.initialPhone,
    required this.onSent,
  });

  final String locationId;
  final RestaurantMenuDto menu;
  final String initialPhone;
  final VoidCallback onSent;

  @override
  ConsumerState<BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends ConsumerState<BookingForm> {
  late final BookingDraft _draft = BookingDraft(contactPhone: widget.initialPhone);
  late final TextEditingController _phone = TextEditingController(text: widget.initialPhone);
  final TextEditingController _note = TextEditingController();
  bool _sending = false;
  bool _sent = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _phone.addListener(() => setState(() => _draft.contactPhone = _phone.text.trim()));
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
        _sent = false;
        _errorMessage = null;
      });

  Future<void> _pickDate() async {
    final l10n = AppLocalizations.of(context);
    final picked = await showAmansiDatePicker(
      context: context,
      initialDate: _draft.date ?? _today,
      firstDate: _today,
      lastDate: _today.add(const Duration(days: BookingDraft.maxDaysAhead)),
      doneLabel: l10n.bookingDoneAction,
    );
    if (picked != null) _edit(() => _draft.changeDate(picked));
  }

  Future<void> _addDish() async {
    final localeName = Localizations.localeOf(context).languageCode;
    final product = await showAmansiModalSheet<MenuProductDto>(
      context: context,
      builder: (sheetContext) => _DishPicker(
        products: widget.menu.allProducts.toList(),
        localeName: localeName,
        onPick: (picked) => Navigator.of(sheetContext).pop(picked),
      ),
    );
    if (product == null || !mounted) return;
    await showAmansiModalSheet<void>(
      context: context,
      builder: (_) => ItemSheetBody(
        product: product,
        actionLabel: (l10n, total) => '${l10n.bookingAddDishAction} · $total',
        onSubmit: (_, selection) async {
          _edit(() => _draft.addDish(DraftDish.fromSelection(selection)));
          return const ItemSubmission.added();
        },
      ),
    );
  }

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _errorMessage = null;
    });
    try {
      await ref.read(bookingRepositoryProvider).create(_draft.toRequest(widget.locationId));
      if (!mounted) return;
      _draft.reset();
      _note.clear();
      setState(() {
        _sending = false;
        _sent = true;
      });
      widget.onSent();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _errorMessage = describeBookingError(context, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final total = _draft.estimatedTotal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.newBookingTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: AmansiSpacing.m),
        _Section(
          label: l10n.bookingDateLabel,
          child: AmansiTappable(
            onTap: _pickDate,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AmansiSpacing.m),
              decoration: BoxDecoration(
                color: AmansiColors.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _draft.date == null
                    ? l10n.bookingChooseDate
                    : DateFormat.yMMMMEEEEd(localeName).format(_draft.date!),
              ),
            ),
          ),
        ),
        _Section(
          label: l10n.bookingGuestsLabel,
          child: Row(
            children: [
              AmansiQuantityStepper(
                quantity: _draft.partySize,
                onIncrement: _draft.partySize < BookingDraft.maxPartySize
                    ? () => _edit(() => _draft.changePartySize(_draft.partySize + 1))
                    : null,
                onDecrement:
                    _draft.partySize > 1 ? () => _edit(() => _draft.changePartySize(_draft.partySize - 1)) : null,
              ),
            ],
          ),
        ),
        _Section(label: l10n.bookingTimeLabel, child: _slots(l10n)),
        _Section(
          label: l10n.bookingOccasionLabel,
          child: Wrap(
            spacing: AmansiSpacing.s,
            runSpacing: AmansiSpacing.s,
            children: [
              for (final occasion in Occasion.values)
                AmansiChip(
                  label: occasionLabel(l10n, occasion),
                  selected: occasion == _draft.occasion,
                  onPressed: () => _edit(() => _draft.occasion = occasion),
                ),
            ],
          ),
        ),
        _Section(
          label: l10n.bookingNoteLabel,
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
        _Section(
          label: l10n.bookingPhoneLabel,
          child: PhoneNumberField(controller: _phone, placeholder: l10n.bookingPhoneHint),
        ),
        _Section(
          label: l10n.bookingDishesTitle,
          hint: l10n.bookingDishesHint,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var index = 0; index < _draft.dishes.length; index++)
                _DishRow(
                  dish: _draft.dishes[index],
                  localeName: localeName,
                  removeLabel: l10n.bookingRemoveDishAction,
                  onRemove: () => _edit(() => _draft.removeDish(index)),
                ),
              AmansiButton(label: l10n.bookingAddDishAction, secondary: true, onPressed: _addDish),
              if (total != null) ...[
                const SizedBox(height: AmansiSpacing.s),
                Text(
                  '${l10n.bookingEstimatedTotal} · ${total.format(localeName)}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ],
          ),
        ),
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
            child: Text(_errorMessage!, style: const TextStyle(color: AmansiColors.danger)),
          ),
        if (_sent)
          Padding(
            padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
            child: Text(l10n.bookingSentMessage, style: const TextStyle(color: AmansiColors.success)),
          ),
        SizedBox(
          width: double.infinity,
          child: AmansiButton(
            label: l10n.bookingSendAction,
            loading: _sending,
            onPressed: _draft.isReady ? _send : null,
          ),
        ),
      ],
    );
  }

  Widget _slots(AppLocalizations l10n) {
    final day = _draft.date;
    if (day == null) {
      return Text(l10n.bookingPickDateFirst, style: const TextStyle(color: AmansiColors.textMuted));
    }
    final query = (locationId: widget.locationId, day: day, partySize: _draft.partySize);
    return ref.watch(bookingSlotsProvider(query)).when(
          loading: () => const ShimmerLine(width: 200),
          error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(bookingSlotsProvider(query))),
          data: (slots) => slots.isEmpty
              ? Text(l10n.bookingNoSlotsMessage, style: const TextStyle(color: AmansiColors.textMuted))
              : Wrap(
                  spacing: AmansiSpacing.s,
                  runSpacing: AmansiSpacing.s,
                  children: [
                    for (final slot in slots)
                      AmansiChip(
                        label: formatOperatingTime(slot.startsAt),
                        selected: _draft.slot?.startsAt == slot.startsAt,
                        onPressed: slot.available ? () => _edit(() => _draft.chooseSlot(slot)) : null,
                      ),
                  ],
                ),
        );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.label, required this.child, this.hint});

  final String label;
  final String? hint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          if (hint != null)
            Text(hint!, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12)),
          const SizedBox(height: AmansiSpacing.s),
          child,
        ],
      ),
    );
  }
}

class _DishRow extends StatelessWidget {
  const _DishRow({
    required this.dish,
    required this.localeName,
    required this.removeLabel,
    required this.onRemove,
  });

  final DraftDish dish;
  final String localeName;
  final String removeLabel;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${dish.quantity} × ${dish.productName}', style: const TextStyle(fontWeight: FontWeight.w600)),
                if (dish.optionNames.isNotEmpty)
                  Text(
                    dish.optionNames.join(', '),
                    style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12),
                  ),
              ],
            ),
          ),
          Text(dish.lineTotal.format(localeName)),
          AmansiTappable(
            onTap: onRemove,
            child: Padding(
              padding: const EdgeInsets.all(AmansiSpacing.s),
              child: Text(removeLabel, style: const TextStyle(color: AmansiColors.danger)),
            ),
          ),
        ],
      ),
    );
  }
}

class _DishPicker extends StatelessWidget {
  const _DishPicker({required this.products, required this.localeName, required this.onPick});

  final List<MenuProductDto> products;
  final String localeName;
  final ValueChanged<MenuProductDto> onPick;

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
      children: [
        for (final product in products)
          MenuProductTile(product: product, localeName: localeName, onTap: () => onPick(product)),
      ],
    );
  }
}
