import '../tokens/amansi_colors.dart';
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
    return TextField(
      controller: controller,
      keyboardType: TextInputType.phone,
      autofocus: autofocus,
      onSubmitted: onSubmitted,
      focusNode: focusNode,
      textInputAction: TextInputAction.next,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500, letterSpacing: 1.2),
      decoration: InputDecoration(
        hintText: placeholder,
        hintStyle: const TextStyle(color: Color(0xFFCCCCCC), fontSize: 18, fontWeight: FontWeight.normal),
        errorText: errorText,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(maliCountryCode, style: TextStyle(color: AmansiColors.primary, fontSize: 18, fontWeight: FontWeight.w500)),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 24),
            ],
          ),
        ),
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey.shade300, width: 1)),
        focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.black, width: 1)),
        errorBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.red, width: 1)),
      ),
    );
  }
}
