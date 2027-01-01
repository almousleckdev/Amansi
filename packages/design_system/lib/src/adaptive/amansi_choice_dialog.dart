import 'package:flutter/material.dart';

import '../cards/amansi_image_tile.dart';
import '../icons/amansi_icon_data.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_icon_button.dart';

class AmansiChoiceDialog extends StatelessWidget {
  const AmansiChoiceDialog({
    super.key,
    required this.title,
    required this.detail,
    required this.footer,
    this.body,
    this.summary,
    this.imageUrl,
    this.placeholder = AmansiIcons.restaurant,
  });

  static const _photoSize = 64.0;
  static const _shortScreen = 500.0;
  static const _largestShareOfScreen = 0.8;

  final String title;
  final Widget detail;
  final Widget footer;
  final Widget? body;
  final Widget? summary;
  final String? imageUrl;
  final AmansiIconData placeholder;

  Widget _header(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.s, AmansiSpacing.s),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AmansiImageTile(url: imageUrl, size: _photoSize, placeholder: placeholder, borderRadius: 12),
        const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
              ),
              const SizedBox(height: AmansiSpacing.xs),
              detail,
            ],
          ),
        ),
        AmansiIconButton(
          icon: AmansiIcons.close,
          tooltip: MaterialLocalizations.of(context).closeButtonLabel,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final isShort = screenHeight < MediaQuery.textScalerOf(context).scale(_shortScreen);
    final header = _header(context);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: isShort ? screenHeight : screenHeight * _largestShareOfScreen),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!isShort) header,
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isShort) header,
                  if (body case final body?)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AmansiSpacing.m,
                        AmansiSpacing.s,
                        AmansiSpacing.m,
                        AmansiSpacing.m,
                      ),
                      child: body,
                    ),
                ],
              ),
            ),
          ),
          if (!isShort) ?summary,
          footer,
        ],
      ),
    );
  }
}
