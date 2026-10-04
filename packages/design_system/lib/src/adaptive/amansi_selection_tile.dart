import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_platform.dart';

class AmansiSelectionTile extends StatelessWidget {
  const AmansiSelectionTile({
    super.key,
    required this.title,
    this.trailingText,
    required this.selected,
    required this.multiple,
    required this.onChanged,
  });

  final String title;
  final String? trailingText;
  final bool selected;
  final bool multiple;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final trailing = trailingText == null
        ? null
        : Text(trailingText!, style: const TextStyle(color: AmansiColors.textMuted));
    if (isCupertinoPlatform(context)) {
      return CupertinoListTile(
        title: Text(title),
        additionalInfo: trailing,
        trailing: Icon(_cupertinoIcon, color: _markColor),
        onTap: onChanged,
      );
    }
    return Material(
      type: MaterialType.transparency,
      child: ListTile(
        title: Text(title),
        leading: Icon(_materialIcon, color: _markColor),
        trailing: trailing,
        enabled: onChanged != null,
        onTap: onChanged,
      ),
    );
  }

  Color get _markColor => selected ? AmansiColors.primary : AmansiColors.textMuted;

  IconData get _cupertinoIcon {
    if (multiple) return selected ? CupertinoIcons.checkmark_square_fill : CupertinoIcons.square;
    return selected ? CupertinoIcons.checkmark_circle_fill : CupertinoIcons.circle;
  }

  IconData get _materialIcon {
    if (multiple) return selected ? Icons.check_box : Icons.check_box_outline_blank;
    return selected ? Icons.radio_button_checked : Icons.radio_button_unchecked;
  }
}
