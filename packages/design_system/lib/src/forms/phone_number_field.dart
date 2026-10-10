import '../icons/amansi_icons.dart';
import '../icons/amansi_icon.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_input.dart';
import 'mali_phone_input_formatter.dart';
import 'package:flutter/material.dart';

const String maliCountryCode = '+223';

bool isValidLocalPhoneDigits(String value) => RegExp(r'^\d{6,12}$').hasMatch(value);

bool isValidMaliPhoneDigits(String value) => RegExp(r'^\d{8}$').hasMatch(value);

String toE164(String localDigits) => '$maliCountryCode$localDigits';

String localDigitsOf(String? e164) {
  if (e164 == null) return '';
  return e164.startsWith(maliCountryCode) ? e164.substring(maliCountryCode.length) : e164;
}

String maskedLocalDigits(String? e164) {
  final digits = localDigitsOf(e164);
  if (digits.length <= 4) return digits;
  return '${digits.substring(0, 2)}${'*' * (digits.length - 4)}${digits.substring(digits.length - 2)}';
}

class PhoneNumberField extends StatelessWidget {
  const PhoneNumberField({
    super.key,
    required this.controller,
    required this.placeholder,
    this.errorText,
    this.autofocus = false,
    this.onSubmitted,
    this.focusNode,
    this.showCountryCode = true,
  });

  final TextEditingController controller;
  final String placeholder;
  final String? errorText;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final bool showCountryCode;

  @override
  Widget build(BuildContext context) {
    return AmansiInput(
      controller: controller,
      hintText: placeholder,
      keyboardType: TextInputType.phone,
      inputFormatters: const [MaliPhoneInputFormatter()],
      autofocus: autofocus,
      onSubmitted: onSubmitted,
      focusNode: focusNode,
      textInputAction: TextInputAction.next,
      errorText: errorText,
      prefix: showCountryCode ? const _CountryCodePrefix() : null,
    );
  }
}

class _CountryCodePrefix extends StatelessWidget {
  const _CountryCodePrefix();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AmansiSpacing.s + AmansiSpacing.xs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            maliCountryCode,
            style: TextStyle(color: AmansiColors.primary, fontSize: 15, fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: AmansiSpacing.xs),
          AmansiIcon(AmansiIcons.chevronRight, color: Colors.grey.shade400, size: 24),
        ],
      ),
    );
  }
}
