import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_tokens.dart';
import 'app_buttons.dart';

/// All 9 mandatory data-screen states required by SPEC.md §8.
enum ScreenDataState {
  loading,
  skeleton,
  empty,
  error,
  offline,
  permissionDenied,
  retrying,
  success,
  partial,
}

/// UI_V2 tonal borderless state container (radius 22, padding 18, zero grey outline).
class DataStateView extends StatelessWidget {
  const DataStateView({
    super.key,
    required this.state,
    this.customMessage,
    this.onRetry,
    this.onOpenSettings,
    this.onSearchManually,
  });

  final ScreenDataState state;
  final String? customMessage;
  final VoidCallback? onRetry;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onSearchManually;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final l10n = AppLocalizations.of(context)!;

    if (state == ScreenDataState.skeleton) {
      return Semantics(
        label: l10n.stateSkeleton,
        child: const _StationCardSkeleton(),
      );
    }

    final (IconData icon, Color tint, String message, Widget? action) =
        switch (state) {
      ScreenDataState.loading => (
          Icons.hourglass_top_rounded,
          c.muted,
          customMessage ?? l10n.stateLoading,
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ScreenDataState.skeleton => (
          Icons.view_agenda_outlined,
          c.muted,
          l10n.stateSkeleton,
          null,
        ),
      ScreenDataState.empty => (
          Icons.search_off_rounded,
          c.muted,
          customMessage ?? l10n.stateEmpty,
          onSearchManually != null
              ? SecondaryButton(
                  label: l10n.actionSearchManually,
                  onPressed: onSearchManually,
                )
              : null,
        ),
      ScreenDataState.error => (
          Icons.error_outline_rounded,
          c.error,
          customMessage ?? l10n.stateError,
          onRetry != null
              ? PrimaryButton(label: l10n.actionRetry, onPressed: onRetry)
              : null,
        ),
      ScreenDataState.offline => (
          Icons.cloud_off_rounded,
          c.warning,
          customMessage ?? l10n.stateOffline,
          onRetry != null
              ? SecondaryButton(label: l10n.actionRetry, onPressed: onRetry)
              : null,
        ),
      ScreenDataState.permissionDenied => (
          Icons.location_off_rounded,
          c.warning,
          customMessage ?? l10n.statePermissionDenied,
          Wrap(
            spacing: V2Space.sm,
            runSpacing: V2Space.sm,
            children: [
              if (onSearchManually != null)
                PrimaryButton(
                  label: l10n.actionSearchManually,
                  onPressed: onSearchManually,
                ),
              if (onOpenSettings != null)
                SecondaryButton(
                  label: l10n.actionOpenSettings,
                  onPressed: onOpenSettings,
                ),
            ],
          ),
        ),
      ScreenDataState.retrying => (
          Icons.sync_rounded,
          c.warning,
          customMessage ?? l10n.stateRetrying,
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ScreenDataState.success => (
          Icons.check_circle_outline_rounded,
          c.accent,
          customMessage ?? l10n.stateSuccess,
          null,
        ),
      ScreenDataState.partial => (
          Icons.info_outline_rounded,
          c.warning,
          customMessage ?? l10n.statePartial,
          onRetry != null
              ? SecondaryButton(label: l10n.actionRetry, onPressed: onRetry)
              : null,
        ),
    };

    return Semantics(
      liveRegion: state == ScreenDataState.error || state == ScreenDataState.offline,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(V2Space.cardPadding),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(V2Radii.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: tint, size: 22),
                const SizedBox(width: V2Space.gap),
                Expanded(
                  child: Text(
                    message,
                    style: Theme.of(context).textTheme.bodyMedium,
                    softWrap: true,
                  ),
                ),
              ],
            ),
            if (action != null) ...[
              const SizedBox(height: V2Space.gap),
              action,
            ],
          ],
        ),
      ),
    );
  }
}

class _StationCardSkeleton extends StatelessWidget {
  const _StationCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    Widget bar(double widthFactor, double height) => FractionallySizedBox(
          widthFactor: widthFactor,
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: c.raised,
              borderRadius: BorderRadius.circular(V2Radii.pill),
            ),
          ),
        );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(V2Space.cardPadding),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(V2Radii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          bar(0.68, 18),
          const SizedBox(height: V2Space.gap),
          bar(0.45, 24),
          const SizedBox(height: V2Space.gap),
          bar(0.82, 14),
        ],
      ),
    );
  }
}

/// Compact inline tonal status banner (zero grey outlines).
class StateStatusBanner extends StatelessWidget {
  const StateStatusBanner({
    super.key,
    required this.state,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final ScreenDataState state;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final (IconData icon, Color tint) = switch (state) {
      ScreenDataState.loading => (Icons.hourglass_top_rounded, c.muted),
      ScreenDataState.skeleton => (Icons.view_agenda_outlined, c.muted),
      ScreenDataState.empty => (Icons.search_off_rounded, c.muted),
      ScreenDataState.error => (Icons.error_outline_rounded, c.error),
      ScreenDataState.offline => (Icons.cloud_off_rounded, c.warning),
      ScreenDataState.permissionDenied => (Icons.location_off_rounded, c.warning),
      ScreenDataState.retrying => (Icons.sync_rounded, c.warning),
      ScreenDataState.partial => (Icons.info_outline_rounded, c.warning),
      ScreenDataState.success => (Icons.check_circle_outline_rounded, c.accent),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: V2Space.cardPadding,
        vertical: V2Space.gap,
      ),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(V2Radii.tile),
      ),
      child: Row(
        children: [
          Icon(icon, color: tint, size: 20),
          const SizedBox(width: V2Space.gap),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: state == ScreenDataState.retrying ? null : onAction,
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}
