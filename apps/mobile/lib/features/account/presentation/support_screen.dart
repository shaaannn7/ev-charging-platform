import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_chips.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../application/account_controller.dart';

/// UI_V2 Support ticket creation + ticket history screen.
class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key, this.debugStateOverride});

  /// Strictly passed from dev flavor wrapper; always null in release builds.
  final ScreenDataState? debugStateOverride;

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen> {
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  String? _localError;
  bool _submitting = false;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppLocalizations l10n) async {
    final subject = _subjectController.text.trim();
    final message = _messageController.text.trim();
    if (subject.isEmpty || message.isEmpty) {
      setState(() => _localError = l10n.supportValidationError);
      return;
    }
    setState(() {
      _localError = null;
      _submitting = true;
    });
    final res = await ref
        .read(supportControllerProvider.notifier)
        .submitTicket(subject: subject, message: message);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (res.ok) {
      _subjectController.clear();
      _messageController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.supportSubmittedNotice)),
      );
    } else {
      final msg = res.notConfigured
          ? l10n.homeNoApiConfigured
          : (res.isOffline ? l10n.stateOffline : l10n.stateError);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;
    final view = ref.watch(supportControllerProvider);
    final effectiveState = widget.debugStateOverride ?? view.dataState;
    final showList = effectiveState == ScreenDataState.success ||
        effectiveState == ScreenDataState.partial;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            V2Space.screenMargin,
            V2Space.sm,
            V2Space.screenMargin,
            24,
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
                      context.go('/profile');
                    }
                  },
                ),
                const SizedBox(width: V2Space.gap),
                Expanded(
                  child: Text(
                    l10n.supportTitle,
                    style: tt.displaySmall,
                    softWrap: true,
                  ),
                ),
              ],
            ),
            if (view.isSampleData) ...[
              const SizedBox(height: V2Space.sm),
              SampleChip(tooltip: l10n.sampleDataTooltip),
            ],
            const SizedBox(height: V2Space.xl),
            Text(l10n.supportNewTicketTitle, style: tt.headlineSmall),
            const SizedBox(height: V2Space.gap),
            TextField(
              controller: _subjectController,
              decoration: InputDecoration(
                filled: true,
                fillColor: c.card,
                labelText: l10n.supportSubjectLabel,
                hintText: l10n.supportSubjectHint,
              ),
            ),
            const SizedBox(height: V2Space.gap),
            TextField(
              controller: _messageController,
              maxLines: 3,
              decoration: InputDecoration(
                filled: true,
                fillColor: c.card,
                labelText: l10n.supportMessageLabel,
                hintText: l10n.supportMessageHint,
                errorText: _localError,
              ),
            ),
            const SizedBox(height: V2Space.cardPadding),
            PrimaryButton(
              label: l10n.supportSubmitCta,
              expand: true,
              onPressed: _submitting ? null : () => _submit(l10n),
            ),
            const SizedBox(height: V2Space.xl),
            Text(l10n.supportHistoryTitle, style: tt.headlineSmall),
            const SizedBox(height: V2Space.gap),
            if (effectiveState != ScreenDataState.success)
              DataStateView(
                state: effectiveState,
                customMessage: view.notConfigured
                    ? l10n.homeNoApiConfigured
                    : (effectiveState == ScreenDataState.empty
                        ? l10n.supportEmpty
                        : null),
                onRetry: () => ref
                    .read(supportControllerProvider.notifier)
                    .load(retrying: true),
              ),
            if (showList) ...[
              for (final ticket in view.tickets) ...[
                TonalCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ticket.subject, style: tt.headlineSmall),
                      const SizedBox(height: 6),
                      Text(ticket.message, style: tt.bodyMedium),
                      const SizedBox(height: V2Space.sm),
                      Wrap(
                        spacing: V2Space.sm,
                        runSpacing: V2Space.xs,
                        children: [
                          InfoPill(
                            label: ticket.statusLabel,
                            toneColor: c.warning,
                            backgroundColor: V2Effects.tonalTint(
                              c.warning,
                              c.raised,
                              alpha: 0.14,
                            ),
                          ),
                          Text(ticket.createdAtLabel, style: tt.bodySmall),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: V2Space.gap),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
