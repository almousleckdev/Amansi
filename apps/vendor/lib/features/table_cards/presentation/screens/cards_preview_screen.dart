import 'dart:typed_data';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/action_button.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../data/card_size.dart';
import '../../data/document_printer.dart';
import '../../data/table_card.dart';
import '../providers/cards_document_builder_provider.dart';
import '../providers/document_printer_provider.dart';
import '../widgets/page_picture.dart';

class CardsPreviewScreen extends ConsumerStatefulWidget {
  const CardsPreviewScreen({super.key, required this.cards, required this.size});

  final List<TableCard> cards;
  final CardSize size;

  @override
  ConsumerState<CardsPreviewScreen> createState() => _CardsPreviewScreenState();
}

class _CardsPreviewScreenState extends ConsumerState<CardsPreviewScreen> {
  late final Future<Uint8List> _document = _build();

  Future<Uint8List> _build() async {
    final account = await ref.read(vendorAccountProvider.future);
    return ref.read(cardsDocumentBuilderProvider)(
      restaurant: account.businessName,
      cards: widget.cards,
      size: widget.size,
    );
  }

  Future<void> _send(Future<void> Function(DocumentPrinter printer, Uint8List document, String name) send) async {
    final l10n = AppLocalizations.of(context);
    try {
      await send(ref.read(documentPrinterProvider), await _document, l10n.cardsFileName);
    } on Exception {
      if (mounted) showAmansiMessage(context, l10n.printFailedMessage, tone: AmansiMessageTone.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = widget.size.pagesFor(widget.cards.length);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.cardsPreviewTitle),
      bottomNavigationBar: AmansiBottomBar(
        child: Row(
          spacing: AmansiSpacing.s,
          children: [
            Expanded(
              child: ActionButton.secondary(
                label: l10n.sharePdfAction,
                onPressed: () => _send((printer, document, name) => printer.share(document, name)),
              ),
            ),
            Expanded(
              child: ActionButton(
                label: l10n.printAction,
                onPressed: () => _send((printer, document, name) => printer.print(document, name)),
              ),
            ),
          ],
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        itemCount: pages + 1,
        separatorBuilder: (_, _) => const SizedBox(height: AmansiSpacing.m),
        itemBuilder: (_, index) => index == 0
            ? MutedNote([l10n.a4Pages(pages), if (widget.size != CardSize.large) l10n.cutNote].join(' '))
            : PagePicture(document: _document, page: index - 1),
      ),
    );
  }
}
