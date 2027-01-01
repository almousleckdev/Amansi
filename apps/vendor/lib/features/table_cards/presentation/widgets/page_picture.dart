import 'dart:typed_data';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/document_printer_provider.dart';

class PagePicture extends ConsumerStatefulWidget {
  const PagePicture({super.key, required this.document, required this.page});

  final Future<Uint8List> document;
  final int page;

  @override
  ConsumerState<PagePicture> createState() => _PagePictureState();
}

class _PagePictureState extends ConsumerState<PagePicture> {
  static const _a4Ratio = 210 / 297;

  late final Future<Uint8List> _picture = _draw();

  Future<Uint8List> _draw() async => ref.read(documentPrinterProvider).pictureOf(await widget.document, widget.page);

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: _a4Ratio,
    child: FutureBuilder(
      future: _picture,
      builder: (context, drawn) => switch (drawn) {
        AsyncSnapshot(:final data?) => DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            border: Border.all(color: AmansiColors.shimmerBase),
          ),
          child: Image.memory(data, fit: BoxFit.contain),
        ),
        AsyncSnapshot(hasError: true) => Center(child: MutedNote(AppLocalizations.of(context).previewFailedMessage)),
        _ => const ShimmerBox(width: double.infinity, height: double.infinity),
      },
    ),
  );
}
