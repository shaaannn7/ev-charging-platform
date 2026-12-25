import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/domain/charging_models.dart';
import '../../../core/domain/saved_stations_state.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_chips.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/availability_pill.dart';
import '../../../core/widgets/compatibility_badge.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/vehicle_platform.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/auth_state.dart';
import '../application/station_details_controller.dart';
import '../domain/station_detail_models.dart';
import 'widgets/station_detail_sections.dart';
import 'widgets/station_detail_sheets.dart';

/// UI_V2 Station Details screen:
/// - Floating round back button (+ dev-only small "Sample" chip).
/// - Unbranded EV charger hero on soft ring stage.
/// - Large station name (`28/700` Manrope — largest text).
/// - Fit badge with one-line reason (or Add EV prompt when no vehicle selected).
/// - Two stat tiles (max kW, distance), availability strip, connectors card,
///   receipt-style price card, hours & access, source & reports.
/// - Bottom bar: single green Navigate pill + round Save and Report buttons.
class StationDetailsScreen extends ConsumerWidget {
  const StationDetailsScreen({
    super.key,
    required this.stationId,
    this.debugStateOverride,
  });

  final String stationId;

  /// Strictly passed from dev flavor wrapper; always null in release builds.
  final ScreenDataState? debugStateOverride;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;
    final view = ref.watch(stationDetailControllerProvider(stationId));
    final savedIds = ref.watch(savedStationIdsProvider);
    final session = ref.watch(sessionProvider);
    final hasVehicle = session.primaryVehicleLabel != null;
    final vehicleUnverified = session.primaryVehicleIsUnverified;
    final effectiveState = debugStateOverride ?? view.dataState;
    final detail = view.detail;
    final isSaved = savedIds.contains(stationId);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final width = MediaQuery.sizeOf(context).width;
    final stackTiles = textScale >= 1.6 || width < 360;

    final showContent = detail != null &&
        (effectiveState == ScreenDataState.success ||
            effectiveState == ScreenDataState.partial);

    // Show breakdown modal trigger only if there are extra hidden rows beyond the inline card.
    final showTariffModal = detail != null && detail.priceBreakdown.length > 3;

    final double? maxKw = detail == null
        ? null
        : detail.connectors
            .map((conn) => conn.maxPowerKw)
            .whereType<double>()
            .fold<double?>(null, (acc, v) => acc == null ? v : math.max(acc, v));
    final maxKwText = maxKw == null
        ? l10n.feeNotAvailable
        : '${maxKw % 1 == 0 ? maxKw.toStringAsFixed(0) : maxKw.toStringAsFixed(1)} kW';

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            V2Space.screenMargin,
            V2Space.sm,
            V2Space.screenMargin,
            28,
          ),
          children: [
            // Top chrome: Round back button + dev-only "Sample" chip
            Row(
              children: [
                RoundIconButton(
                  icon: Icons.arrow_back_rounded,
                  backgroundColor: c.card,
                  semanticLabel:
                      MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      context.go('/home');
                    }
                  },
                ),
                const Spacer(),
                if (detail != null && detail.isSampleData)
                  SampleChip(tooltip: l10n.sampleDataTooltip),
              ],
            ),
            const SizedBox(height: V2Space.sm),

            if (effectiveState != ScreenDataState.success) ...[
              DataStateView(
                state: effectiveState,
                customMessage: view.notConfigured
                    ? l10n.homeNoApiConfigured
                    : (effectiveState == ScreenDataState.empty
                        ? l10n.stationDetailsNotFound
                        : null),
                onRetry: () => ref
                    .read(stationDetailControllerProvider(stationId).notifier)
                    .load(retrying: true),
              ),
              if (showContent) const SizedBox(height: V2Space.gap),
            ],

            if (showContent) ...[
              // Charger hero render on soft ring stage
              VehiclePlatformStage(
                asset: EvAsset.charger,
                semanticLabel: detail.name,
                height: stackTiles ? 136 : 196,
                showRing: true,
              ),
              const SizedBox(height: V2Space.sm),

              // Large station name (28/700 — largest text) + operator & address
              Text(detail.name, style: tt.displaySmall, softWrap: true),
              const SizedBox(height: 6),
              Text(
                '${detail.operatorName} · ${detail.address}',
                style: tt.bodySmall?.copyWith(color: c.muted),
                softWrap: true,
              ),
              const SizedBox(height: V2Space.gap),

              // Fit badge with one-line reason (or Add EV prompt when no vehicle selected)
              if (hasVehicle)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CompatibilityBadge(verdict: detail.verdict),
                    const SizedBox(height: 8),
                    Text(
                      detail.verdictReason,
                      style: tt.bodyMedium?.copyWith(color: c.text),
                      softWrap: true,
                    ),
                    if (vehicleUnverified) ...[
                      const SizedBox(height: 4),
                      Text(
                        l10n.stationDetailsVehicleUnverifiedNote,
                        style: tt.bodySmall?.copyWith(color: c.warning),
                        softWrap: true,
                      ),
                    ],
                  ],
                )
              else
                TonalCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.stationDetailsAddVehiclePrompt,
                        style: tt.bodyMedium,
                        softWrap: true,
                      ),
                      const SizedBox(height: V2Space.gap),
                      SecondaryButton(
                        label: l10n.stationDetailsAddVehicleCta,
                        icon: Icons.electric_car_rounded,
                        onPressed: () => context.push('/garage/add'),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),

              // Two stat tiles: max kW & distance (stacked at large text / narrow phones)
              if (stackTiles) ...[
                StatTile(
                  icon: Icons.bolt_rounded,
                  iconColor: hasVehicle ? c.accent : c.muted,
                  label: hasVehicle ? 'Max power' : 'Station max',
                  value: maxKwText,
                ),
                const SizedBox(height: V2Space.gap),
                StatTile(
                  icon: Icons.near_me_rounded,
                  iconColor: c.muted,
                  label: 'Distance',
                  value: l10n.distanceKmFormat(
                    detail.distanceKm.toStringAsFixed(1),
                  ),
                ),
              ] else
                Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        icon: Icons.bolt_rounded,
                        iconColor: hasVehicle ? c.accent : c.muted,
                        label: hasVehicle ? 'Max power' : 'Station max',
                        value: maxKwText,
                      ),
                    ),
                    const SizedBox(width: V2Space.gap),
                    Expanded(
                      child: StatTile(
                        icon: Icons.near_me_rounded,
                        iconColor: c.muted,
                        label: 'Distance',
                        value: l10n.distanceKmFormat(
                          detail.distanceKm.toStringAsFixed(1),
                        ),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: V2Space.gap),

              // Availability & freshness strip
              TonalCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AvailabilityPill(
                      availability: detail.availability,
                      freshness: detail.freshness,
                      lastReportedAgeLabel: detail.lastReportedAgeLabel,
                    ),
                    if (detail.connectors.isNotEmpty) ...[
                      const SizedBox(height: V2Space.gap),
                      _ConnectorStatusStrip(connectors: detail.connectors),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: V2Space.gap),

              // Connectors card (before price card per UI_V2.md)
              StationConnectorsSection(
                connectors: detail.connectors,
                showCompatibility: hasVehicle,
                onConnectorTap: (conn) => showConnectorDetailSheet(
                  context,
                  conn,
                  sourceTag: detail.sourceTag,
                  showCompatibility: hasVehicle,
                ),
              ),
              const SizedBox(height: V2Space.gap),

              // Receipt-style price card
              StationPriceSection(
                lines: detail.priceBreakdown,
                onViewBreakdown: showTariffModal
                    ? () => showTariffBreakdownSheet(
                          context,
                          detail.priceBreakdown,
                          sourceName: detail.sourceName,
                          lastSyncedLabel: detail.lastSyncedLabel,
                        )
                    : null,
              ),
              const SizedBox(height: V2Space.gap),

              // Hours & access
              StationHoursSection(
                hours: detail.hoursText,
                access: detail.accessText,
                parking: detail.parkingText,
              ),
              const SizedBox(height: V2Space.gap),

              // Source & reports
              StationSourceReportsSection(detail: detail),
            ],
          ],
        ),
      ),
      bottomNavigationBar: showContent
          ? _buildBottomBar(context, ref, l10n, c, detail, isSaved)
          : null,
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    EvSemanticColors c,
    StationDetailData detail,
    bool isSaved,
  ) {
    void onNavigate() {
      final lat = detail.latitude.toStringAsFixed(5);
      final lng = detail.longitude.toStringAsFixed(5);
      Clipboard.setData(ClipboardData(text: 'geo:$lat,$lng'));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.stationDetailsNavigateCopied(lat, lng))),
      );
    }

    void onSave() {
      final added = ref.read(savedStationIdsProvider.notifier).toggle(detail.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            added ? l10n.stationDetailsSaved : l10n.stationDetailsUnsaved,
          ),
        ),
      );
    }

    void onReport() => context.push('/stations/${detail.id}/report');

    final compactBar = MediaQuery.textScalerOf(context).scale(1.0) >= 1.6 &&
        MediaQuery.sizeOf(context).width < 360;

    return Container(
      color: c.bg,
      padding: EdgeInsets.fromLTRB(
        compactBar ? 14 : V2Space.screenMargin,
        10,
        compactBar ? 14 : V2Space.screenMargin,
        12,
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: PrimaryButton(
                label: l10n.actionNavigate,
                icon: Icons.directions_rounded,
                expand: true,
                onPressed: onNavigate,
              ),
            ),
            SizedBox(width: compactBar ? 8 : V2Space.gap),
            RoundIconButton(
              icon: isSaved
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              selected: isSaved,
              backgroundColor: c.raised,
              semanticLabel:
                  isSaved ? l10n.stationDetailsSavedActive : l10n.actionSave,
              onPressed: onSave,
            ),
            const SizedBox(width: V2Space.sm),
            RoundIconButton(
              icon: Icons.flag_outlined,
              backgroundColor: c.raised,
              semanticLabel: l10n.actionReport,
              onPressed: onReport,
            ),
          ],
        ),
      ),
    );
  }
}

class _ConnectorStatusStrip extends StatelessWidget {
  const _ConnectorStatusStrip({required this.connectors});

  final List<ConnectorDetail> connectors;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    return ExcludeSemantics(
      child: Row(
        children: [
          for (int i = 0; i < connectors.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(V2Radii.pill),
                  color: switch (connectors[i].availability) {
                    AvailabilityKind.available =>
                      connectors[i].freshness == FreshnessKind.live
                          ? c.accent
                          : c.warning,
                    AvailabilityKind.occupied => c.warning,
                    AvailabilityKind.outOfOrder ||
                    AvailabilityKind.offline =>
                      c.error,
                    AvailabilityKind.unknown => c.raised,
                  },
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
