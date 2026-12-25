import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../application/reports_controller.dart';
import '../domain/report_models.dart';

/// UI_V2 Community report submission + confirmation flow.
class SubmitReportScreen extends ConsumerStatefulWidget {
  const SubmitReportScreen({
    super.key,
    required this.stationId,
    this.onViewHistory,
    this.onBackToStation,
  });

  final String stationId;
  final VoidCallback? onViewHistory;
  final VoidCallback? onBackToStation;

  @override
  ConsumerState<SubmitReportScreen> createState() => _SubmitReportScreenState();
}

class _SubmitReportScreenState extends ConsumerState<SubmitReportScreen> {
  final TextEditingController _noteController = TextEditingController();
  ReportCategory _category = ReportCategory.notWorking;
  PhotoEvidenceAttachment? _evidence;
  bool _submitting = false;
  ScreenDataState? _errorState;
  String? _errorMessage;
  String? _submittedId;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String _categoryLabel(AppLocalizations l10n, ReportCategory cat) =>
      switch (cat) {
        ReportCategory.notWorking => l10n.reportCategoryNotWorking,
        ReportCategory.wrongPrice => l10n.reportCategoryWrongPrice,
        ReportCategory.wrongConnector => l10n.reportCategoryWrongConnector,
        ReportCategory.closedOrBlocked => l10n.reportCategoryClosedOrBlocked,
        ReportCategory.wrongLocation => l10n.reportCategoryWrongLocation,
        ReportCategory.other => l10n.reportCategoryOther,
      };

  Future<void> _pickPhoto(AppLocalizations l10n) async {
    final picker = ref.read(photoEvidencePickerProvider);
    final selected = await picker.pickPhoto();
    if (!mounted) return;
    if (selected == null && picker.isPlaceholder) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.reportPhotoPlaceholderNotice)),
      );
      return;
    }
    setState(() => _evidence = selected);
  }

  Future<void> _submit(AppLocalizations l10n) async {
    setState(() {
      _submitting = true;
      _errorState = null;
      _errorMessage = null;
    });
    final res = await ref.read(reportsRepositoryProvider).submitReport(
          stationId: widget.stationId,
          category: _category,
          note: _noteController.text,
          evidence: _evidence,
        );
    if (!mounted) return;
    if (res.ok) {
      ref.read(reportsHistoryControllerProvider.notifier).load();
      setState(() {
        _submitting = false;
        _submittedId = res.reportId;
      });
    } else if (res.notConfigured) {
      setState(() {
        _submitting = false;
        _errorState = ScreenDataState.error;
        _errorMessage = l10n.homeNoApiConfigured;
      });
    } else if (res.isOffline) {
      setState(() {
        _submitting = false;
        _errorState = ScreenDataState.offline;
      });
    } else if (res.requiresSignIn) {
      setState(() {
        _submitting = false;
        _errorState = ScreenDataState.partial;
        _errorMessage = l10n.reportGuestBanner;
      });
    } else {
      setState(() {
        _submitting = false;
        _errorState = ScreenDataState.error;
        _errorMessage = res.errorMessage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;

    if (_submittedId != null) {
      return Scaffold(
        backgroundColor: c.bg,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(V2Space.screenMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                Icon(Icons.check_circle_rounded, size: 52, color: c.accent),
                const SizedBox(height: V2Space.cardPadding),
                Text(l10n.reportConfirmationTitle, style: tt.displaySmall),
                const SizedBox(height: V2Space.sm),
                Text(l10n.reportConfirmationBody, style: tt.bodyMedium),
                const SizedBox(height: V2Space.sm),
                Text(
                  l10n.reportConfirmationRef(_submittedId!),
                  style: withTabularFigures(tt.bodySmall!),
                ),
                const SizedBox(height: V2Space.xl),
                PrimaryButton(
                  label: l10n.reportViewHistoryCta,
                  expand: true,
                  onPressed:
                      widget.onViewHistory ?? () => context.go('/reports'),
                ),
                const SizedBox(height: V2Space.sm),
                SecondaryButton(
                  label: l10n.reportBackToStationCta,
                  expand: true,
                  onPressed: widget.onBackToStation ??
                      () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/stations/${widget.stationId}');
                        }
                      },
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            V2Space.screenMargin,
            V2Space.sm,
            V2Space.screenMargin,
            28,
          ),
          children: [
            Row(
              children: [
                RoundIconButton(
                  icon: Icons.arrow_back_rounded,
                  backgroundColor: c.card,
                  semanticLabel:
                      MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/stations/${widget.stationId}');
                    }
                  },
                ),
                const SizedBox(width: V2Space.gap),
                Expanded(
                  child: Text(
                    l10n.reportTitle,
                    style: tt.displaySmall,
                    softWrap: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: V2Space.xl),
            Text(l10n.reportCategoryLabel, style: tt.headlineSmall),
            const SizedBox(height: V2Space.gap),
            Wrap(
              spacing: V2Space.sm,
              runSpacing: V2Space.sm,
              children: [
                for (final cat in ReportCategory.values)
                  ChoiceChip(
                    label: Text(_categoryLabel(l10n, cat)),
                    selected: _category == cat,
                    onSelected: (_) => setState(() => _category = cat),
                  ),
              ],
            ),
            const SizedBox(height: V2Space.xl),
            Text(l10n.reportNoteLabel, style: tt.titleMedium),
            const SizedBox(height: V2Space.sm),
            TextField(
              controller: _noteController,
              maxLines: 3,
              decoration: InputDecoration(
                filled: true,
                fillColor: c.card,
                hintText: l10n.reportNoteHint,
              ),
            ),
            const SizedBox(height: V2Space.xl),
            TonalCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.reportPhotoSectionTitle, style: tt.headlineSmall),
                  const SizedBox(height: 4),
                  Text(l10n.reportPhotoPrivacyNote, style: tt.bodySmall),
                  const SizedBox(height: V2Space.gap),
                  if (_evidence != null) ...[
                    Text(_evidence!.fileName, style: tt.bodyMedium),
                    const SizedBox(height: V2Space.sm),
                    SecondaryButton(
                      label: l10n.reportRemovePhotoCta,
                      icon: Icons.close_rounded,
                      onPressed: () => setState(() => _evidence = null),
                    ),
                  ] else
                    SecondaryButton(
                      label: l10n.reportAddPhotoCta,
                      icon: Icons.add_a_photo_outlined,
                      onPressed: () => _pickPhoto(l10n),
                    ),
                ],
              ),
            ),
            if (_errorState != null) ...[
              const SizedBox(height: V2Space.gap),
              DataStateView(
                state: _errorState!,
                customMessage: _errorMessage,
                onRetry: () => _submit(l10n),
              ),
            ],
            const SizedBox(height: V2Space.xl),
            PrimaryButton(
              label: _submitting
                  ? l10n.reportSubmittingLabel
                  : l10n.reportSubmitCta,
              expand: true,
              onPressed: _submitting ? null : () => _submit(l10n),
            ),
          ],
        ),
      ),
    );
  }
}
