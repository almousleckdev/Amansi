import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_input.dart';
import 'package:flutter/material.dart';

const String maliCountryCode = '+223';

bool isValidLocalPhoneDigits(String value) => RegExp(r'^\d{6,12}$').hasMatch(value);

String toE164(String localDigits) => '$maliCountryCode$localDigits';

class PhoneNumberField extends StatelessWidget {
  const PhoneNumberField({
    super.key,
    required this.controller,
    required this.placeholder,
    this.errorText,
    this.autofocus = false,
    this.onSubmitted,
    this.focusNode,
  });

  final TextEditingController controller;
  final String placeholder;
  final String? errorText;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return AmansiInput(
      controller: controller,
      hintText: placeholder,
      keyboardType: TextInputType.phone,
      autofocus: autofocus,
      onSubmitted: onSubmitted,
      focusNode: focusNode,
      textInputAction: TextInputAction.next,
      errorText: errorText,
      prefix: Padding(
        padding: const EdgeInsets.only(right: AmansiSpacing.s + AmansiSpacing.xs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              maliCountryCode,
              style: TextStyle(color: AmansiColors.primary, fontSize: 18, fontWeight: FontWeight.w500),
            ),
            const SizedBox(width: AmansiSpacing.xs),
            AmansiIcon(AmansiIcons.chevronRight, color: Colors.grey.shade400, size: 24),
          ],
        ),
      ),
    );
  }
}
