import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_chips.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/expandable_nav_bar.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/auth_state.dart';
import '../application/garage_controller.dart';
import '../domain/garage_models.dart';
import '../domain/vehicle_models.dart';
import 'widgets/vehicle_silhouette.dart';

/// UI_V2 Garage screen:
/// - Clean header + round "+" button (+ small dev-only "Sample" chip).
/// - Primary EV spotlight hero on soft green ring platform, large 28/700 name,
///   "Unverified" chip, and 4 spec tiles (battery kWh, max AC kW, max DC kW, connector).
/// - Secondary EVs rendered with real unbranded transparent PNG renders (no code art).
/// - Floating rounded bottom navigation capsule (`extendBody: true`).
class GarageListScreen extends ConsumerWidget {
  const GarageListScreen({
    super.key,
    this.debugStateOverride,
    this.onAddVehicle,
    this.onOpenVehicle,
  });

  /// Strictly passed from dev flavor wrapper; always null in release builds.
  final ScreenDataState? debugStateOverride;
  final VoidCallback? onAddVehicle;
  final ValueChanged<String>? onOpenVehicle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;
    final view = ref.watch(garageControllerProvider);
    final session = ref.watch(sessionProvider);
    final effectiveState = debugStateOverride ?? view.dataState;
    final showList = effectiveState == ScreenDataState.success ||
        effectiveState == ScreenDataState.partial;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final navReserve = bottomInset + 88.0;

    String categoryLabel(VehicleCategory cat) => switch (cat) {
          VehicleCategory.twoWheeler => l10n.addVehicleCategoryTwoWheeler,
          VehicleCategory.threeWheeler => l10n.addVehicleCategoryThreeWheeler,
          VehicleCategory.fourWheeler => l10n.addVehicleCategoryFourWheeler,
        };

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
              itemCount: showList ? view.vehicles.length + 2 : 2,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Large title + Sample chip + round "+" add button
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.garageTitle,
                              style: tt.displaySmall,
                              softWrap: true,
                            ),
                          ),
                          const SizedBox(width: V2Space.sm),
                          RoundIconButton(
                            icon: Icons.add_rounded,
                            backgroundColor: c.card,
                            semanticLabel: l10n.garageAddCta,
                            onPressed:
                                onAddVehicle ?? () => context.push('/garage/add'),
                          ),
                        ],
                      ),
                      if (view.isSampleData) ...[
                        const SizedBox(height: V2Space.sm),
                        SampleChip(tooltip: l10n.sampleDataTooltip),
                      ],
                      const SizedBox(height: V2Space.gap),
                      if (!session.isAuthenticated || view.requiresSignIn) ...[
                        TonalCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.garageGuestSyncBanner,
                                style: tt.bodyMedium,
                              ),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DataStateView(
                          state: effectiveState,
                          customMessage: view.notConfigured
                              ? l10n.homeNoApiConfigured
                              : (effectiveState == ScreenDataState.empty
                                  ? l10n.garageEmptyMessage
                                  : null),
                          onRetry: () => ref
                              .read(garageControllerProvider.notifier)
                              .load(retrying: true),
                          onSearchManually:
                              effectiveState == ScreenDataState.empty
                                  ? null
                                  : (onAddVehicle ??
                                      () => context.push('/garage/add')),
                        ),
                        if (effectiveState == ScreenDataState.empty) ...[
                          const SizedBox(height: V2Space.gap),
                          PrimaryButton(
                            label: l10n.garageAddCta,
                            expand: true,
                            onPressed: onAddVehicle ??
                                () => context.push('/garage/add'),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                final entry = view.vehicles[index - 2];
                void open() {
                  if (onOpenVehicle != null) {
                    onOpenVehicle!(entry.vehicle.vehicleId);
                  } else {
                    context.push('/garage/${entry.vehicle.vehicleId}');
                  }
                }

                Future<void> setPrimary() async {
                  final updated = await ref
                      .read(garageControllerProvider.notifier)
                      .setPrimary(entry.vehicle.vehicleId);
                  if (!context.mounted || updated == null) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        l10n.garagePrimaryUpdated(updated.vehicle.displayLabel),
                      ),
                    ),
                  );
                }

                if (entry.isPrimary) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: V2Space.gap),
                    child: _PrimaryVehicleSpotlight(
                      entry: entry,
                      onTap: open,
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: V2Space.gap),
                  child: _GarageVehicleCard(
                    entry: entry,
                    categoryLabel: categoryLabel(entry.vehicle.category),
                    onTap: open,
                    onSetPrimary: setPrimary,
                  ),
                );
              },
            ),
            // Soft bottom fade so cards scroll cleanly behind the floating nav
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
                      colors: [
                        c.bg.withValues(alpha: 0.0),
                        c.bg,
                        c.bg,
                      ],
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
        selectedIndex: 1,
        sessionOverride: session,
      ),
    );
  }
}

/// Spotlight card for the user's primary EV — matches UI_V2.md Garage spec:
/// render on ring platform, large 28/700 name, "Unverified" chip, and 4 spec tiles.
class _PrimaryVehicleSpotlight extends StatelessWidget {
  const _PrimaryVehicleSpotlight({
    required this.entry,
    required this.onTap,
  });

  final GarageVehicleEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;
    final v = entry.vehicle;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final width = MediaQuery.sizeOf(context).width;
    final stackTiles = textScale >= 1.5 || width < 360;

    String fmtKw(double? kw) => kw == null
        ? l10n.addVehicleNotListed
        : '${kw % 1 == 0 ? kw.toStringAsFixed(0) : kw.toStringAsFixed(1)} kW';

    String fmtKwh(double? kwh) => kwh == null
        ? l10n.addVehicleNotListed
        : '${kwh % 1 == 0 ? kwh.toStringAsFixed(0) : kwh.toStringAsFixed(1)} kWh';

    final tBattery = StatTile(
      icon: Icons.battery_charging_full_rounded,
      iconColor: c.muted,
      label: 'Battery kWh',
      value: fmtKwh(v.batteryKwh),
    );
    final tAc = StatTile(
      icon: Icons.power_outlined,
      iconColor: c.accent,
      label: 'Max AC kW',
      value: fmtKw(v.maxAcKw),
    );
    final tDc = StatTile(
      icon: Icons.bolt_rounded,
      iconColor: c.accent,
      label: 'Max DC kW',
      value: fmtKw(v.maxDcKw),
    );
    final tConn = StatTile(
      icon: Icons.ev_station_rounded,
      iconColor: c.muted,
      label: 'Connector',
      value: v.connectorLabels.isNotEmpty
          ? v.connectorLabels.first
          : l10n.addVehicleNotListed,
    );

    return Semantics(
      button: true,
      label: v.displayLabel,
      child: TonalCard(
        selected: true,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: V2Space.sm,
                    runSpacing: 6,
                    children: [
                      InfoPill(
                        label: l10n.garagePrimaryBadge,
                        toneColor: c.accent,
                        backgroundColor:
                            V2Effects.tonalTint(c.accent, c.card, alpha: 0.14),
                      ),
                      InfoPill(
                        label: v.isVerified
                            ? l10n.addVehicleVerifiedBadge
                            : l10n.unverifiedSpecBadge,
                        toneColor: v.isVerified ? c.accent : c.warning,
                        backgroundColor: V2Effects.tonalTint(
                          v.isVerified ? c.accent : c.warning,
                          c.card,
                          alpha: 0.14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: V2Space.xs),
                Icon(Icons.chevron_right_rounded, color: c.muted),
              ],
            ),
            const SizedBox(height: V2Space.sm),
            VehicleSilhouette(
              category: v.category,
              isPrimary: true,
              showPedestalRing: true,
              width: double.infinity,
              height: stackTiles ? 140 : 184,
            ),
            const SizedBox(height: V2Space.sm),
            Text(
              '${v.modelName} ${v.name}',
              style: tt.displaySmall,
              softWrap: true,
            ),
            const SizedBox(height: 2),
            Text(
              v.modelYear != null ? '${v.makeName} · ${v.modelYear}' : v.makeName,
              style: withTabularFigures(tt.bodySmall!),
              softWrap: true,
            ),
            const SizedBox(height: V2Space.gap),
            if (stackTiles) ...[
              tBattery,
              const SizedBox(height: V2Space.sm),
              tAc,
              const SizedBox(height: V2Space.sm),
              tDc,
              const SizedBox(height: V2Space.sm),
              tConn,
            ] else ...[
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: tBattery),
                    const SizedBox(width: V2Space.sm),
                    Expanded(child: tAc),
                  ],
                ),
              ),
              const SizedBox(height: V2Space.sm),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: tDc),
                    const SizedBox(width: V2Space.sm),
                    Expanded(child: tConn),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GarageVehicleCard extends StatelessWidget {
  const _GarageVehicleCard({
    required this.entry,
    required this.categoryLabel,
    required this.onTap,
    required this.onSetPrimary,
  });

  final GarageVehicleEntry entry;
  final String categoryLabel;
  final VoidCallback onTap;
  final VoidCallback onSetPrimary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;
    final v = entry.vehicle;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final width = MediaQuery.sizeOf(context).width;
    final stackRender = textScale >= 1.4 || width < 360;

    final makeYear =
        v.modelYear != null ? '${v.makeName} · ${v.modelYear}' : v.makeName;

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${v.modelName} ${v.name}',
          style: tt.headlineSmall,
          softWrap: true,
        ),
        const SizedBox(height: 2),
        Text(
          makeYear,
          style: withTabularFigures(tt.bodySmall!),
          softWrap: true,
        ),
      ],
    );

    return Semantics(
      button: true,
      label: v.displayLabel,
      child: TonalCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (stackRender) ...[
              Row(
                children: [
                  VehicleSilhouette(
                    category: v.category,
                    width: 88,
                    height: 62,
                  ),
                  const Spacer(),
                  Icon(Icons.chevron_right_rounded, color: c.muted),
                ],
              ),
              const SizedBox(height: V2Space.sm),
              titleBlock,
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  VehicleSilhouette(
                    category: v.category,
                    width: 96,
                    height: 68,
                  ),
                  const SizedBox(width: V2Space.gap),
                  Expanded(child: titleBlock),
                  const SizedBox(width: V2Space.xs),
                  Icon(Icons.chevron_right_rounded, color: c.muted),
                ],
              ),
            const SizedBox(height: V2Space.gap),
            Wrap(
              spacing: V2Space.sm,
              runSpacing: V2Space.xs,
              children: [
                InfoPill(label: categoryLabel),
                InfoPill(
                  label: v.isVerified
                      ? l10n.addVehicleVerifiedBadge
                      : l10n.unverifiedSpecBadge,
                  toneColor: v.isVerified ? c.accent : c.warning,
                  backgroundColor: V2Effects.tonalTint(
                    v.isVerified ? c.accent : c.warning,
                    c.raised,
                    alpha: 0.14,
                  ),
                ),
              ],
            ),
            if (v.connectorLabels.isNotEmpty) ...[
              const SizedBox(height: V2Space.sm),
              Text(v.connectorLabels.join(' · '), style: tt.bodySmall),
            ],
            const SizedBox(height: V2Space.gap),
            SecondaryButton(
              label: l10n.garageSetPrimaryCta,
              onPressed: onSetPrimary,
            ),
          ],
        ),
      ),
    );
  }
}
