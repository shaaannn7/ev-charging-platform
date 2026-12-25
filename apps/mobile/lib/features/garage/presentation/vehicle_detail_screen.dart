import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_chips.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../application/garage_controller.dart';
import '../domain/vehicle_models.dart';
import 'widgets/vehicle_silhouette.dart';

/// UI_V2 Vehicle Details screen:
/// - Round back button (+ small dev-only "Sample" chip).
/// - Unbranded vehicle PNG render on soft concentric green ring platform.
/// - Large 28/700 model name + "Unverified" chip.
/// - 4 stat tiles: battery kWh, max AC kW, max DC kW, connector.
/// - NO battery %, range, mileage, lock, or engine controls (no vehicle data link).
class VehicleDetailScreen extends ConsumerWidget {
  const VehicleDetailScreen({
    super.key,
    required this.vehicleId,
    this.debugStateOverride,
  });

  final String vehicleId;

  /// Strictly passed from dev flavor wrapper; always null in release builds.
  final ScreenDataState? debugStateOverride;

  Future<void> _confirmRemove(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    VehicleVariant v,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.garageRemoveDialogTitle),
        content: Text(l10n.garageRemoveDialogBody(v.displayLabel)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.garageCancelCta),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.garageConfirmRemoveCta),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await ref.read(garageControllerProvider.notifier).removeVehicle(v.vehicleId);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.garageRemovedNotice(v.displayLabel))),
    );
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/garage');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;
    final view = ref.watch(garageControllerProvider);
    final effectiveState = debugStateOverride ?? view.dataState;
    final entry = view.vehicles
        .where((e) => e.vehicle.vehicleId == vehicleId)
        .firstOrNull;
    final showDetail = entry != null &&
        (effectiveState == ScreenDataState.success ||
            effectiveState == ScreenDataState.partial);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final width = MediaQuery.sizeOf(context).width;
    final stackTiles = textScale >= 1.5 || width < 360;

    String fmtKw(double? kw) => kw == null
        ? l10n.addVehicleNotListed
        : '${kw % 1 == 0 ? kw.toStringAsFixed(0) : kw.toStringAsFixed(1)} kW';

    String fmtKwh(double? kwh) => kwh == null
        ? l10n.addVehicleNotListed
        : '${kwh % 1 == 0 ? kwh.toStringAsFixed(0) : kwh.toStringAsFixed(1)} kWh';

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
            // Top bar: Round back button + dev-only small "Sample" chip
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
                      context.go('/garage');
                    }
                  },
                ),
                const Spacer(),
                if (view.isSampleData)
                  SampleChip(tooltip: l10n.sampleDataTooltip),
              ],
            ),
            const SizedBox(height: V2Space.sm),

            if (!showDetail) ...[
              DataStateView(
                state: entry == null ? ScreenDataState.empty : effectiveState,
                customMessage: entry == null ? l10n.vehicleDetailNotFound : null,
                onRetry: () => ref
                    .read(garageControllerProvider.notifier)
                    .load(retrying: true),
              ),
              if (entry == null) ...[
                const SizedBox(height: V2Space.gap),
                SecondaryButton(
                  label: l10n.vehicleDetailBackCta,
                  onPressed: () => context.go('/garage'),
                ),
              ],
            ] else ...[
              // Vehicle render on concentric green ring platform
              VehicleSilhouette(
                category: entry.vehicle.category,
                isPrimary: entry.isPrimary,
                showPedestalRing: true,
                width: double.infinity,
                height: stackTiles ? 148 : 210,
              ),
              const SizedBox(height: V2Space.sm),

              // Large vehicle name (28/700 — largest text) + make/year + chips
              Text(
                '${entry.vehicle.modelName} ${entry.vehicle.name}',
                textAlign: TextAlign.center,
                style: tt.displaySmall,
                softWrap: true,
              ),
              const SizedBox(height: 4),
              Text(
                entry.vehicle.modelYear != null
                    ? '${entry.vehicle.makeName} · ${entry.vehicle.modelYear}'
                    : entry.vehicle.makeName,
                textAlign: TextAlign.center,
                style: withTabularFigures(tt.bodySmall!),
              ),
              const SizedBox(height: V2Space.gap),
              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: V2Space.sm,
                  runSpacing: V2Space.xs,
                  children: [
                    if (entry.isPrimary)
                      InfoPill(
                        label: l10n.garagePrimaryBadge,
                        toneColor: c.accent,
                        backgroundColor:
                            V2Effects.tonalTint(c.accent, c.card, alpha: 0.14),
                      ),
                    InfoPill(
                      label: entry.vehicle.isVerified
                          ? l10n.addVehicleVerifiedBadge
                          : l10n.unverifiedSpecBadge,
                      toneColor:
                          entry.vehicle.isVerified ? c.accent : c.warning,
                      backgroundColor: V2Effects.tonalTint(
                        entry.vehicle.isVerified ? c.accent : c.warning,
                        c.card,
                        alpha: 0.14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 4 UI_V2 spec tiles: battery kWh, max AC kW, max DC kW, connector
              _VehicleSpecGrid(
                stackVertically: stackTiles,
                batteryValue: fmtKwh(entry.vehicle.batteryKwh),
                maxAcValue: fmtKw(entry.vehicle.maxAcKw),
                maxDcValue: fmtKw(entry.vehicle.maxDcKw),
                connectorValue: entry.vehicle.connectorLabels.isNotEmpty
                    ? entry.vehicle.connectorLabels.first
                    : l10n.addVehicleNotListed,
                acLabel: 'Max AC kW',
                dcLabel: 'Max DC kW',
              ),
              const SizedBox(height: V2Space.gap),

              // Supported connectors list + Unverified disclaimer
              TonalCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.addVehicleConnectorsLabel,
                      style: tt.headlineSmall,
                    ),
                    const SizedBox(height: V2Space.gap),
                    Wrap(
                      spacing: V2Space.sm,
                      runSpacing: V2Space.sm,
                      children: entry.vehicle.connectorLabels.isEmpty
                          ? [
                              InfoPill(
                                label: l10n.addVehicleNotListed,
                                toneColor: c.muted,
                              ),
                            ]
                          : [
                              for (final s in entry.vehicle.connectorLabels)
                                InfoPill(
                                  icon: Icons.ev_station_rounded,
                                  label: s,
                                ),
                            ],
                    ),
                    if (!entry.vehicle.isVerified) ...[
                      const SizedBox(height: V2Space.gap),
                      Text(
                        l10n.addVehicleUnverifiedDisclaimer,
                        style: tt.bodySmall?.copyWith(color: c.warning),
                        softWrap: true,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              if (!entry.isPrimary) ...[
                PrimaryButton(
                  label: l10n.garageSetPrimaryCta,
                  expand: true,
                  onPressed: () async {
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
                  },
                ),
                const SizedBox(height: V2Space.sm),
              ],
              SecondaryButton(
                label: l10n.garageRemoveCta,
                icon: Icons.delete_outline_rounded,
                expand: true,
                onPressed: () =>
                    _confirmRemove(context, ref, l10n, entry.vehicle),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _VehicleSpecGrid extends StatelessWidget {
  const _VehicleSpecGrid({
    required this.stackVertically,
    required this.batteryValue,
    required this.maxAcValue,
    required this.maxDcValue,
    required this.connectorValue,
    required this.acLabel,
    required this.dcLabel,
  });

  final bool stackVertically;
  final String batteryValue;
  final String maxAcValue;
  final String maxDcValue;
  final String connectorValue;
  final String acLabel;
  final String dcLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final t1 = StatTile(
      icon: Icons.battery_charging_full_rounded,
      iconColor: c.muted,
      label: 'Battery kWh',
      value: batteryValue,
      backgroundColor: c.card,
    );
    final t2 = StatTile(
      icon: Icons.power_outlined,
      iconColor: c.accent,
      label: acLabel,
      value: maxAcValue,
      backgroundColor: c.card,
    );
    final t3 = StatTile(
      icon: Icons.bolt_rounded,
      iconColor: c.accent,
      label: dcLabel,
      value: maxDcValue,
      backgroundColor: c.card,
    );
    final t4 = StatTile(
      icon: Icons.ev_station_rounded,
      iconColor: c.muted,
      label: 'Connector',
      value: connectorValue,
      backgroundColor: c.card,
    );

    if (stackVertically) {
      return Column(
        children: [
          t1,
          const SizedBox(height: V2Space.gap),
          t2,
          const SizedBox(height: V2Space.gap),
          t3,
          const SizedBox(height: V2Space.gap),
          t4,
        ],
      );
    }

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: t1),
              const SizedBox(width: V2Space.gap),
              Expanded(child: t2),
            ],
          ),
        ),
        const SizedBox(height: V2Space.gap),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: t3),
              const SizedBox(width: V2Space.gap),
              Expanded(child: t4),
            ],
          ),
        ),
      ],
    );
  }
}
