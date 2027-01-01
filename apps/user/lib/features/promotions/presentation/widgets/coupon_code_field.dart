import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/generated/app_localizations.dart';

class CouponCodeField extends StatefulWidget {
  const CouponCodeField({super.key, required this.onApply, this.initialCode = ''});

  static const maxLength = 20;
  static const minLength = 4;

  final String initialCode;
  final ValueChanged<String> onApply;

  @override
  State<CouponCodeField> createState() => _CouponCodeFieldState();
}

class _CouponCodeFieldState extends State<CouponCodeField> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialCode);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.couponHaveCode, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        const SizedBox(height: AmansiSpacing.s),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s),
          decoration: BoxDecoration(color: AmansiColors.surfaceMuted, borderRadius: BorderRadius.circular(12)),
          child: AmansiInput(
            hintText: l10n.checkoutCouponHint,
            controller: _controller,
            style: AmansiInputStyle.plain,
            inputFormatters: [
              LengthLimitingTextInputFormatter(CouponCodeField.maxLength),
              FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
              TextInputFormatter.withFunction((previous, next) => next.copyWith(text: next.text.toUpperCase())),
            ],
          ),
        ),
        const SizedBox(height: AmansiSpacing.s),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (_, value, _) => AmansiButton(
            label: l10n.checkoutCouponApply,
            onPressed: value.text.length >= CouponCodeField.minLength ? () => widget.onApply(value.text) : null,
          ),
        ),
      ],
    );
  }
}
