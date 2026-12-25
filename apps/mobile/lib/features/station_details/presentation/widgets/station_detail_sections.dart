import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/availability_pill.dart';
import '../../../../core/widgets/compatibility_badge.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/station_detail_models.dart';

/// UI_V2 tonal borderless section container (`r=22`, `padding=18`, zero grey outlines).
class StationSectionCard extends StatelessWidget {
  const StationSectionCard({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TonalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: V2Space.gap),
          child,
        ],
      ),
    );
  }
}

/// UI_V2 receipt-style price card with crisp tabular values and tonal divider.
/// Missing fees always read "Not available"; missing energy tariff reads "Price not available".
class StationPriceSection extends StatelessWidget {
  const StationPriceSection({
    super.key,
    required this.lines,
    this.onViewBreakdown,
  });

  final List<TariffLine> lines;
  final VoidCallback? onViewBreakdown;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return StationSectionCard(
      title: l10n.stationDetailsPriceSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < lines.length; i++) ...[
            if (i == 1 && lines.length > 1) const ReceiptDivider(),
            ReceiptRow(
              label: lines[i].label,
              value: lines[i].formattedValue ??
                  (lines[i].isFee
                      ? l10n.feeNotAvailable
                      : l10n.priceNotAvailable),
              emphasized: i == 0 && lines[i].formattedValue != null,
              mutedValue: lines[i].formattedValue == null,
            ),
          ],
          if (onViewBreakdown != null) ...[
            const SizedBox(height: V2Space.xs),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onViewBreakdown,
                icon: const Icon(Icons.receipt_long_outlined, size: 18),
                label: Text(l10n.tariffSheetViewAction),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class StationConnectorsSection extends StatelessWidget {
  const StationConnectorsSection({
    super.key,
    required this.connectors,
    this.showCompatibility = true,
    this.onConnectorTap,
  });

  final List<ConnectorDetail> connectors;
  final bool showCompatibility;
  final ValueChanged<ConnectorDetail>? onConnectorTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;

    return StationSectionCard(
      title: l10n.stationDetailsConnectorsSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onConnectorTap != null && connectors.isNotEmpty) ...[
            Text(l10n.connectorSheetTapHint, style: tt.bodySmall),
            const SizedBox(height: V2Space.gap),
          ],
          for (int i = 0; i < connectors.length; i++) ...[
            if (i > 0) const ReceiptDivider(),
            _ConnectorRow(
              connector: connectors[i],
              showCompatibility: showCompatibility,
              c: c,
              tt: tt,
              l10n: l10n,
              onTap: onConnectorTap != null
                  ? () => onConnectorTap!(connectors[i])
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}

class _ConnectorRow extends StatelessWidget {
  const _ConnectorRow({
    required this.connector,
    required this.showCompatibility,
    required this.c,
    required this.tt,
    required this.l10n,
    this.onTap,
  });

  final ConnectorDetail connector;
  final bool showCompatibility;
  final EvSemanticColors c;
  final TextTheme tt;
  final AppLocalizations l10n;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final kw = connector.maxPowerKw;
    final formattedKw = kw == null
        ? null
        : (kw % 1 == 0 ? kw.toStringAsFixed(0) : kw.toStringAsFixed(1));
    final content = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: V2Space.sm,
                runSpacing: V2Space.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(connector.standardLabel, style: tt.titleMedium),
                  if (formattedKw != null)
                    Text(
                      showCompatibility
                          ? l10n.maxPowerFormat(formattedKw)
                          : l10n.connectorMaxPowerFormat(formattedKw),
                      style: withTabularFigures(
                        tt.labelMedium!.copyWith(
                          color: showCompatibility ? c.accent : c.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              Text(connector.speedLabel, style: tt.bodySmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: V2Space.sm,
                runSpacing: V2Space.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (showCompatibility)
                    CompatibilityBadge(verdict: connector.verdict),
                  AvailabilityPill(
                    availability: connector.availability,
                    freshness: connector.freshness,
                    lastReportedAgeLabel: connector.lastReportedAgeLabel,
                  ),
                ],
              ),
              if (connector.note != null) ...[
                const SizedBox(height: 6),
                Text(connector.note!, style: tt.bodySmall),
              ],
            ],
          ),
        ),
        if (onTap != null) Icon(Icons.chevron_right_rounded, color: c.muted),
      ],
    );

    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(V2Radii.tile),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: V2Space.minTouchTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: content,
        ),
      ),
    );
  }
}

class StationHoursSection extends StatelessWidget {
  const StationHoursSection({
    super.key,
    required this.hours,
    required this.access,
    required this.parking,
  });

  final String hours;
  final String access;
  final String parking;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;

    Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 84, child: Text(label, style: tt.bodySmall)),
              const SizedBox(width: V2Space.sm),
              Expanded(child: Text(value, style: tt.bodyMedium)),
            ],
          ),
        );

    return StationSectionCard(
      title: l10n.stationDetailsHoursSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          row(l10n.stationDetailsHoursLabel, hours),
          row(l10n.stationDetailsAccessLabel, access),
          row(l10n.stationDetailsParkingLabel, parking),
        ],
      ),
    );
  }
}

class StationSourceReportsSection extends StatelessWidget {
  const StationSourceReportsSection({required this.detail, super.key});

  final StationDetailData detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final c = context.evColors;

    return StationSectionCard(
      title: l10n.stationDetailsSourceSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.stationDetailsSourceLabel(detail.sourceName),
            style: tt.bodyMedium,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.stationDetailsLastSynced(detail.lastSyncedLabel),
            style: tt.bodySmall,
          ),
          const ReceiptDivider(),
          if (detail.reports.isEmpty)
            Text(l10n.stationDetailsNoReports, style: tt.bodySmall)
          else
            for (final r in detail.reports)
              Padding(
                padding: const EdgeInsets.only(bottom: V2Space.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.flag_outlined, size: 16, color: c.muted),
                    const SizedBox(width: V2Space.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.categoryLabel, style: tt.bodyMedium),
                          Text(
                            '${r.submittedAtLabel} · ${r.statusLabel}',
                            style: tt.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
