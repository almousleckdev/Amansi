import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/rider_page.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../support/data/support_category.dart';
import '../../../support/presentation/screens/report_issue_screen.dart';
import '../../data/driver_document_dto.dart';
import '../providers/document_file_picker_provider.dart';
import '../providers/documents_provider.dart';
import '../widgets/document_row.dart';

class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  static const _maxYearsAhead = 20;

  bool _busy = false;

  Future<DateTime?> _pickExpiry() {
    final now = DateTime.now();
    final l10n = AppLocalizations.of(context);
    return showAmansiDatePicker(
      context: context,
      initialDate: DateTime(now.year + 1, now.month, now.day),
      firstDate: now.add(const Duration(days: 1)),
      lastDate: DateTime(now.year + _maxYearsAhead, now.month, now.day),
      doneLabel: l10n.docPickExpiryDone,
    );
  }

  Future<void> _run(Future<void> Function() action, String successMessage) async {
    setState(() => _busy = true);
    try {
      await action();
      ref.invalidate(documentsProvider);
      if (mounted) showAmansiMessage(context, successMessage, tone: AmansiMessageTone.success);
    } on ApiException catch (error) {
      if (mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _upload(DriverDocumentDto document) async {
    final l10n = AppLocalizations.of(context);
    final path = await ref.read(documentFilePickerProvider)(context);
    if (path == null || !mounted) return;
    final expiry = await _pickExpiry();
    if (expiry == null) return;
    await _run(
      () => ref.read(profileRepositoryProvider).renewDocument(document.type, path, expiry),
      l10n.docRenewedMessage,
    );
  }

  Future<void> _addExpiry(DriverDocumentDto document) async {
    final l10n = AppLocalizations.of(context);
    final expiry = await _pickExpiry();
    if (expiry == null) return;
    await _run(
      () => ref.read(profileRepositoryProvider).setDocumentExpiry(document.type, expiry),
      l10n.docExpirySavedMessage,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final documents = ref.watch(documentsProvider);
    return RiderPage(
      title: l10n.documentsTitle,
      showBack: true,
      body: documents.when(
        loading: () => const ShimmerListView(),
        error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(documentsProvider)),
        data: (items) => IgnorePointer(
          ignoring: _busy,
          child: Opacity(
            opacity: _busy ? 0.6 : 1,
            child: ListView(
              padding: const EdgeInsets.all(AmansiSpacing.m),
              children: [
                Text(l10n.docsIntro, style: const TextStyle(color: AmansiColors.textMuted, height: 1.4)),
                const SizedBox(height: AmansiSpacing.m),
                for (final document in items)
                  DocumentRow(
                    document: document,
                    onUpload: () => _upload(document),
                    onAddExpiry: () => _addExpiry(document),
                  ),
                Text(
                  l10n.docIdentityNote,
                  style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: AmansiSpacing.m),
                AmansiButton(
                  label: l10n.requestChangeAction,
                  secondary: true,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ReportIssueScreen(
                        category: SupportCategory.other,
                        title: l10n.requestChangeTitle,
                        hint: l10n.requestChangeHint,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
