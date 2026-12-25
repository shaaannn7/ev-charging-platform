import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_chips.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/expandable_nav_bar.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/station_card.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/auth_state.dart';
import '../application/saved_controller.dart';

/// UI_V2 Saved stations screen:
/// large header (+ small dev-only Sample chip), borderless tonal cards,
/// guest sync prompt, remove with Undo, and floating bottom nav capsule.
class SavedStationsScreen extends ConsumerWidget {
  const SavedStationsScreen({
    super.key,
    this.debugStateOverride,
    this.onOpenStation,
    this.onBrowseChargers,
    this.onSignIn,
  });

  /// Strictly passed from dev flavor wrapper; always null in release builds.
  final ScreenDataState? debugStateOverride;
  final ValueChanged<String>? onOpenStation;
  final VoidCallback? onBrowseChargers;
  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;
    final view = ref.watch(savedControllerProvider);
    final session = ref.watch(sessionProvider);
    final isAuthenticated = session.isAuthenticated;
    final hasVehicle = session.primaryVehicleLabel != null;
    final effectiveState = debugStateOverride ?? view.dataState;
    final showList = effectiveState == ScreenDataState.success ||
        effectiveState == ScreenDataState.partial;
    final navReserve = MediaQuery.paddingOf(context).bottom + 88.0;

    return Scaffold(
      backgroundColor: c.bg,
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            ListView.builder(
              padding: EdgeInsets.fromLTRB(
                V2Space.screenMargin,
                V2Space.sm,
                V2Space.screenMargin,
                navReserve + 24,
              ),
              itemCount: showList ? view.stations.length + 2 : 2,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.savedTitle, style: tt.displaySmall),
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
                              Text(l10n.savedGuestSyncBanner, style: tt.bodyMedium),
                              const SizedBox(height: V2Space.gap),
                              SecondaryButton(
                                label: l10n.savedSignInCta,
                                onPressed:
                                    onSignIn ?? () => context.push('/login'),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DataStateView(
                          state: effectiveState,
                          customMessage: view.notConfigured
                              ? l10n.homeNoApiConfigured
                              : (effectiveState == ScreenDataState.empty
                                  ? l10n.savedEmptyMessage
                                  : null),
                          onRetry: () => ref
                              .read(savedControllerProvider.notifier)
                              .load(retrying: true),
                          onSearchManually:
                              effectiveState == ScreenDataState.empty
                                  ? null
                                  : (onBrowseChargers ??
                                      () => context.go('/home')),
                        ),
                        if (effectiveState == ScreenDataState.empty) ...[
                          const SizedBox(height: V2Space.gap),
                          PrimaryButton(
                            label: l10n.savedBrowseCta,
                            expand: true,
                            onPressed:
                                onBrowseChargers ?? () => context.go('/home'),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                final station = view.stations[index - 2];
                return Padding(
                  padding: const EdgeInsets.only(bottom: V2Space.gap),
                  child: StationCard(
                    key: ValueKey(station.id),
                    station: station,
                    showCompatibility: hasVehicle,
                    onTap: () {
                      if (onOpenStation != null) {
                        onOpenStation!(station.id);
                      } else {
                        context.push('/stations/${station.id}');
                      }
                    },
                    footer: Align(
                      alignment: Alignment.centerRight,
                      child: AccessibleIconButton(
                        icon: Icons.bookmark_remove_outlined,
                        color: c.muted,
                        semanticLabel: l10n.savedRemoveTooltip(station.name),
                        onPressed: () {
                          ref
                              .read(savedControllerProvider.notifier)
                              .remove(station);
                          final messenger = ScaffoldMessenger.of(context);
                          messenger.hideCurrentSnackBar();
                          messenger.showSnackBar(
                            SnackBar(
                              content:
                                  Text(l10n.savedRemovedNotice(station.name)),
                              action: SnackBarAction(
                                label: l10n.savedUndoAction,
                                onPressed: () => ref
                                    .read(savedControllerProvider.notifier)
                                    .restore(station),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: navReserve,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [c.bg.withValues(alpha: 0.0), c.bg, c.bg],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ExpandableNavBar(
        selectedIndex: 2,
        sessionOverride: session,
      ),
    );
  }
}
