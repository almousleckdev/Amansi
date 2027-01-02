import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/booking_draft.dart';
import 'booking_field_tag.dart';

class BookingNoteCard extends StatefulWidget {
  const BookingNoteCard({super.key, required this.note, required this.onChanged, this.title, this.hint});

  final String note;
  final ValueChanged<String> onChanged;
  final String? title;
  final String? hint;

  @override
  State<BookingNoteCard> createState() => _BookingNoteCardState();
}

class _BookingNoteCardState extends State<BookingNoteCard> {
  late final _written = TextEditingController(text: widget.note);

  @override
  void didUpdateWidget(BookingNoteCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.note != _written.text) _written.text = widget.note;
  }

  @override
  void dispose() {
    _written.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiSectionCard(
      title: widget.title ?? l10n.bookingNoteLabel,
      trailing: const BookingFieldTag(isRequired: false),
      child: AmansiTextField(
        controller: _written,
        hintText: widget.hint ?? l10n.bookingNoteHint,
        dense: true,
        minLines: 2,
        maxLines: 4,
        maxLength: BookingDraft.maxNoteLength,
        onChanged: widget.onChanged,
      ),
    );
  }
}
