import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/availability_pill.dart';
import '../../../../core/widgets/compatibility_badge.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/station_detail_models.dart';

/// Opens a tonal UI_V2 modal sheet showing connector specs, compatibility
/// verdict (only when an EV is selected), and separate availability/freshness.
Future<void> showConnectorDetailSheet(
  BuildContext context,
  ConnectorDetail connector, {
  required String sourceTag,
  bool showCompatibility = true,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) {
      final l10n = AppLocalizations.of(ctx)!;
      final tt = Theme.of(ctx).textTheme;
      final kw = connector.maxPowerKw;
      final formattedKw = kw == null
          ? null
          : (kw % 1 == 0 ? kw.toStringAsFixed(0) : kw.toStringAsFixed(1));
      final kwLabel = formattedKw == null
          ? l10n.addVehicleNotListed
          : (showCompatibility
              ? l10n.maxPowerFormat(formattedKw)
              : l10n.connectorMaxPowerFormat(formattedKw));

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            V2Space.screenMargin,
            0,
            V2Space.screenMargin,
            V2Space.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.connectorSheetTitle, style: tt.headlineSmall),
              const SizedBox(height: 4),
              Text(connector.standardLabel, style: tt.titleMedium),
              const ReceiptDivider(),
              _SheetMetricRow(
                label: l10n.connectorSheetSpeedLabel,
                value: connector.speedLabel,
              ),
              const SizedBox(height: V2Space.sm),
              _SheetMetricRow(
                label: l10n.connectorSheetPowerLabel,
                value: kwLabel,
                tabular: true,
              ),
              if (showCompatibility) ...[
                const SizedBox(height: V2Space.gap),
                Text(l10n.connectorSheetCompatibilityLabel, style: tt.bodySmall),
                const SizedBox(height: 6),
                CompatibilityBadge(verdict: connector.verdict),
              ],
              const SizedBox(height: V2Space.gap),
              Text(l10n.connectorSheetAvailabilityLabel, style: tt.bodySmall),
              const SizedBox(height: 6),
              AvailabilityPill(
                availability: connector.availability,
                freshness: connector.freshness,
                lastReportedAgeLabel: connector.lastReportedAgeLabel,
              ),
              if (connector.note != null) ...[
                const SizedBox(height: V2Space.gap),
                Text(l10n.connectorSheetNotesLabel, style: tt.bodySmall),
                const SizedBox(height: 4),
                Text(connector.note!, style: tt.bodyMedium),
              ],
            ],
          ),
        ),
      );
    },
  );
}

/// Opens a tonal receipt-style modal sheet showing full tariff breakdown.
/// Missing tariff lines always read "Price not available" or "Not available".
Future<void> showTariffBreakdownSheet(
  BuildContext context,
  List<TariffLine> lines, {
  required String sourceName,
  required String lastSyncedLabel,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) {
      final l10n = AppLocalizations.of(ctx)!;
      final c = ctx.evColors;
      final tt = Theme.of(ctx).textTheme;

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            V2Space.screenMargin,
            0,
            V2Space.screenMargin,
            V2Space.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.tariffSheetTitle, style: tt.headlineSmall),
              const ReceiptDivider(),
              for (final line in lines)
                ReceiptRow(
                  label: line.label,
                  value: line.formattedValue ??
                      (line.isFee
                          ? l10n.feeNotAvailable
                          : l10n.priceNotAvailable),
                  mutedValue: line.formattedValue == null,
                ),
              const ReceiptDivider(),
              Text(
                l10n.stationDetailsSourceLabel(sourceName),
                style: tt.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.stationDetailsLastSynced(lastSyncedLabel),
                style: tt.bodySmall,
              ),
              const SizedBox(height: V2Space.sm),
              Text(
                l10n.tariffSheetDisclaimer,
                style: tt.bodySmall?.copyWith(color: c.warning),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _SheetMetricRow extends StatelessWidget {
  const _SheetMetricRow({
    required this.label,
    required this.value,
    this.tabular = false,
  });

  final String label;
  final String value;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label, style: tt.bodySmall)),
        const SizedBox(width: V2Space.sm),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: tabular ? withTabularFigures(tt.labelLarge!) : tt.labelLarge,
          ),
        ),
      ],
    );
  }
}
