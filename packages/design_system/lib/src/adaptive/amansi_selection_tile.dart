import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_check_mark.dart';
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
      return CupertinoListTile(title: Text(title), additionalInfo: trailing, trailing: _mark, onTap: onChanged);
    }
    return Material(
      type: MaterialType.transparency,
      child: ListTile(
        title: Text(title),
        leading: _mark,
        trailing: trailing,
        enabled: onChanged != null,
        onTap: onChanged,
      ),
    );
  }

  Widget get _mark => multiple
      ? AmansiCheckMark(selected: selected)
      : Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
          color: selected ? AmansiColors.primary : AmansiColors.textMuted,
        );
}
