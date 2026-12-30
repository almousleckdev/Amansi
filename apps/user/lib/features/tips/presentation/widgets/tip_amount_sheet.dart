import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/generated/app_localizations.dart';

class TipAmountSheet extends StatefulWidget {
  const TipAmountSheet({
    super.key,
    required this.minMinorUnits,
    required this.maxMinorUnits,
    required this.currency,
    this.presets = const [500, 1000, 2000, 5000],
  });

  static const customFieldKey = Key('tip_custom_amount');
  static const confirmKey = Key('tip_confirm');

  final int minMinorUnits;
  final int maxMinorUnits;
  final String currency;
  final List<int> presets;

  @override
  State<TipAmountSheet> createState() => _TipAmountSheetState();
}

class _TipAmountSheetState extends State<TipAmountSheet> {
  final TextEditingController _custom = TextEditingController();
  int? _selected;

  @override
  void initState() {
    super.initState();
    _custom.addListener(_onCustomChanged);
  }

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  void _onCustomChanged() {
    final typed = int.tryParse(_custom.text);
    setState(() => _selected = typed);
  }

  void _pick(int amount) {
    _custom.value = TextEditingValue.empty;
    setState(() => _selected = amount);
  }

  bool get _valid {
    final amount = _selected;
    return amount != null && amount >= widget.minMinorUnits && amount <= widget.maxMinorUnits;
  }

  MoneyDto _money(int amount) => MoneyDto(amountMinorUnits: amount, currency: widget.currency);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final typed = _custom.text.isNotEmpty;
    final outOfRange = typed && !_valid;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AmansiSpacing.l,
        AmansiSpacing.l,
        AmansiSpacing.l,
        AmansiSpacing.l + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.tipSheetTitle, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: AmansiSpacing.xs),
            Text(l10n.tipSheetMessage, style: const TextStyle(color: AmansiColors.textMuted, height: 1.4)),
            const SizedBox(height: AmansiSpacing.m),
            Wrap(
              spacing: AmansiSpacing.s,
              runSpacing: AmansiSpacing.s,
              children: [
                for (final amount in widget.presets)
                  AmansiChip(
                    label: _money(amount).format(localeName),
                    selected: !_custom.text.isNotEmpty && _selected == amount,
                    onPressed: () => _pick(amount),
                  ),
              ],
            ),
            const SizedBox(height: AmansiSpacing.m),
            AmansiInput(
              key: TipAmountSheet.customFieldKey,
              controller: _custom,
              hintText: l10n.tipCustomAmountHint,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
              errorText: outOfRange
                  ? l10n.tipAmountRange(
                      _money(widget.minMinorUnits).format(localeName),
                      _money(widget.maxMinorUnits).format(localeName),
                    )
                  : null,
            ),
            const SizedBox(height: AmansiSpacing.m),
            SizedBox(
              width: double.infinity,
              child: AmansiButton(
                key: TipAmountSheet.confirmKey,
                label: _valid ? l10n.tipPayAction(_money(_selected!).format(localeName)) : l10n.tipChooseAmount,
                pill: true,
                onPressed: _valid ? () => Navigator.of(context).pop(_selected) : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
