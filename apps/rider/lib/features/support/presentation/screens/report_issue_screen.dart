import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/rider_page.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/support_category.dart';

class ReportIssueScreen extends ConsumerStatefulWidget {
  const ReportIssueScreen({
    super.key,
    required this.category,
    this.deliveryId,
    this.title,
    this.hint,
    this.titleInMessage = false,
  });

  final SupportCategory category;
  final String? deliveryId;
  final String? title;
  final String? hint;
  final bool titleInMessage;

  @override
  ConsumerState<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends ConsumerState<ReportIssueScreen> {
  final _controller = TextEditingController();
  bool _sending = false;

  static const _maxMessageLength = 1000;

  String get _messagePrefix => widget.titleInMessage ? '${widget.title}: ' : '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    try {
      await ref
          .read(supportRepositoryProvider)
          .report(
            category: widget.category,
            message: '$_messagePrefix${_controller.text.trim()}',
            deliveryId: widget.deliveryId,
          );
      if (!mounted) return;
      showAmansiMessage(context, AppLocalizations.of(context).reportSentMessage, tone: AmansiMessageTone.success);
      Navigator.of(context).pop();
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _sending = false);
        showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
      }
    }
  }

  String _title(AppLocalizations l10n) => switch (widget.category) {
    SupportCategory.deliveryIssue => l10n.issueDeliveryTitle,
    SupportCategory.customerIssue => l10n.issueCustomerTitle,
    SupportCategory.restaurantIssue => l10n.issueRestaurantTitle,
    SupportCategory.accident => l10n.accidentTitle,
    SupportCategory.lostOrder => l10n.lostOrderTitle,
    SupportCategory.other => l10n.supportTitle,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return RiderPage(
      title: widget.title ?? _title(l10n),
      showBack: true,
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          AmansiInput(
            hintText: widget.hint ?? l10n.reportIssueHint,
            controller: _controller,
            style: AmansiInputStyle.plain,
            minLines: 5,
            maxLines: 8,
            maxLength: _maxMessageLength - _messagePrefix.length,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AmansiSpacing.m),
          AmansiButton(
            label: l10n.sendAction,
            loading: _sending,
            onPressed: _controller.text.trim().isEmpty ? null : _send,
          ),
        ],
      ),
    );
  }
}
