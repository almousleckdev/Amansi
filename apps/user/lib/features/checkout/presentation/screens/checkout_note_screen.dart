import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/checkout_providers.dart';

class CheckoutNoteScreen extends ConsumerStatefulWidget {
  const CheckoutNoteScreen({super.key});

  static const maxLength = 200;

  @override
  ConsumerState<CheckoutNoteScreen> createState() => _CheckoutNoteScreenState();
}

class _CheckoutNoteScreenState extends ConsumerState<CheckoutNoteScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: ref.read(checkoutNoteProvider));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addTag(String tag) {
    final current = _controller.text.trim();
    final next = current.isEmpty ? tag : '$current, $tag';
    if (next.length > CheckoutNoteScreen.maxLength) return;
    _controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
  }

  void _done() {
    ref.read(checkoutNoteProvider.notifier).state = _controller.text.trim();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tags = [
      l10n.checkoutNoteTagNoSpice,
      l10n.checkoutNoteTagLeaveAtDoor,
      l10n.checkoutNoteTagCallMe,
      l10n.checkoutNoteTagNoCutlery,
    ];
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(
        title: l10n.checkoutNoteTitle,
        actions: [AmansiTextButton(label: l10n.checkoutNoteDone, onPressed: _done)],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.s, AmansiSpacing.m, AmansiSpacing.s),
              decoration: BoxDecoration(color: AmansiColors.surfaceMuted, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AmansiInput(
                    hintText: l10n.checkoutNotePlaceholder,
                    controller: _controller,
                    style: AmansiInputStyle.plain,
                    minLines: 4,
                    maxLines: 6,
                    autofocus: true,
                    keyboardType: TextInputType.multiline,
                    inputFormatters: [LengthLimitingTextInputFormatter(CheckoutNoteScreen.maxLength)],
                  ),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _controller,
                    builder: (_, value, _) => Text(
                      '${value.text.length}/${CheckoutNoteScreen.maxLength}',
                      style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AmansiSpacing.m),
            Text(
              l10n.checkoutNoteTagsTitle,
              style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AmansiSpacing.s),
            Wrap(
              spacing: AmansiSpacing.s,
              runSpacing: AmansiSpacing.s,
              children: [
                for (final tag in tags)
                  AmansiFilterChip(
                    label: tag,
                    selected: false,
                    onTap: () => _addTag(tag),
                    backgroundColor: AmansiColors.surfaceMuted,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
