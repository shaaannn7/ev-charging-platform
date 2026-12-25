import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_chips.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/auth_state.dart';
import '../application/reports_controller.dart';
import '../domain/report_models.dart';

/// UI_V2 User report history screen supporting all 9 ScreenDataState values.
class ReportHistoryScreen extends ConsumerWidget {
  const ReportHistoryScreen({super.key, this.debugStateOverride});

  /// Strictly passed from dev flavor wrapper; always null in release builds.
  final ScreenDataState? debugStateOverride;

  String _categoryLabel(AppLocalizations l10n, ReportCategory cat) =>
      switch (cat) {
        ReportCategory.notWorking => l10n.reportCategoryNotWorking,
        ReportCategory.wrongPrice => l10n.reportCategoryWrongPrice,
        ReportCategory.wrongConnector => l10n.reportCategoryWrongConnector,
        ReportCategory.closedOrBlocked => l10n.reportCategoryClosedOrBlocked,
        ReportCategory.wrongLocation => l10n.reportCategoryWrongLocation,
        ReportCategory.other => l10n.reportCategoryOther,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;
    final view = ref.watch(reportsHistoryControllerProvider);
    final isAuthenticated =
        ref.watch(sessionProvider.select((s) => s.isAuthenticated));
    final effectiveState = debugStateOverride ?? view.dataState;
    final showList = effectiveState == ScreenDataState.success ||
        effectiveState == ScreenDataState.partial;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(
            V2Space.screenMargin,
            V2Space.sm,
            V2Space.screenMargin,
            24,
          ),
          itemCount: showList ? view.items.length + 2 : 2,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                          l10n.reportHistoryTitle,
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
                  const SizedBox(height: V2Space.gap),
                  if (!isAuthenticated || view.requiresSignIn) ...[
                    TonalCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.reportGuestBanner, style: tt.bodyMedium),
                          const SizedBox(height: V2Space.gap),
                          SecondaryButton(
                            label: l10n.savedSignInCta,
                            onPressed: () => context.push('/login'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: V2Space.gap),
                  ],
                ],
              );
            }

            if (index == 1) {
              if (effectiveState == ScreenDataState.success) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: V2Space.gap),
                child: DataStateView(
                  state: effectiveState,
                  customMessage: view.notConfigured
                      ? l10n.homeNoApiConfigured
                      : (effectiveState == ScreenDataState.empty
                          ? l10n.reportHistoryEmpty
                          : null),
                  onRetry: () => ref
                      .read(reportsHistoryControllerProvider.notifier)
                      .load(retrying: true),
                ),
              );
            }

            final item = view.items[index - 2];
            return Padding(
              padding: const EdgeInsets.only(bottom: V2Space.gap),
              child: TonalCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.stationName, style: tt.headlineSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: V2Space.sm,
                      runSpacing: V2Space.xs,
                      children: [
                        InfoPill(label: _categoryLabel(l10n, item.category)),
                        InfoPill(
                          label: item.statusLabel,
                          toneColor: c.warning,
                          backgroundColor: V2Effects.tonalTint(
                            c.warning,
                            c.raised,
                            alpha: 0.14,
                          ),
                        ),
                        if (item.hasPhotoEvidence)
                          InfoPill(
                            label: l10n.reportHistoryPhotoTag,
                            toneColor: c.muted,
                          ),
                      ],
                    ),
                    if (item.note != null) ...[
                      const SizedBox(height: V2Space.sm),
                      Text(item.note!, style: tt.bodyMedium),
                    ],
                    const SizedBox(height: V2Space.sm),
                    Text(item.submittedAtLabel, style: tt.bodySmall),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
