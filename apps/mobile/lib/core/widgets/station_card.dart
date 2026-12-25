import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../domain/charging_models.dart';
import '../theme/app_tokens.dart';
import 'app_surfaces.dart';
import 'availability_pill.dart';
import 'compatibility_badge.dart';

/// UI_V2 tonal borderless station card (radius 22, padding 18, gap 12).
/// Answers "Can I charge here, now, and at what price?" at a glance.
/// When [showCompatibility] is false (no EV selected), hides verdict badges
/// and labels power explicitly as the station's maximum kW.
class StationCard extends StatelessWidget {
  const StationCard({
    super.key,
    required this.station,
    required this.onTap,
    this.showCompatibility = true,
    this.footer,
  });

  final StationCardData station;
  final VoidCallback onTap;
  final bool showCompatibility;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    final priceLabel = station.pricePerKwhInr != null
        ? l10n.pricePerKwhFormat(station.pricePerKwhInr!.toStringAsFixed(
            station.pricePerKwhInr! % 1 == 0 ? 0 : 2,
          ))
        : l10n.priceNotAvailable;

    final formattedKw = station.maxPowerKw != null
        ? (station.maxPowerKw! % 1 == 0
            ? station.maxPowerKw!.toStringAsFixed(0)
            : station.maxPowerKw!.toStringAsFixed(1))
        : null;

    final powerLabel = formattedKw != null
        ? (showCompatibility
            ? l10n.maxPowerFormat(formattedKw)
            : l10n.stationMaxPowerFormat(formattedKw))
        : null;

    final distanceLabel = l10n.distanceKmFormat(
      station.distanceKm.toStringAsFixed(1),
    );

    return TonalCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  station.name,
                  style: tt.headlineSmall?.copyWith(color: c.text),
                  softWrap: true,
                ),
              ),
              const SizedBox(width: V2Space.sm),
              Text(
                distanceLabel,
                style: withTabularFigures(
                  tt.labelMedium!.copyWith(color: c.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: V2Space.gap),
          Wrap(
            spacing: V2Space.sm,
            runSpacing: V2Space.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (showCompatibility)
                CompatibilityBadge(verdict: station.verdict),
              if (powerLabel != null)
                Text(
                  powerLabel,
                  style: withTabularFigures(
                    tt.titleMedium!.copyWith(color: c.text),
                  ),
                ),
              if (station.chargerSpeedLabel != null)
                Text(
                  station.chargerSpeedLabel!,
                  style: tt.bodySmall,
                ),
            ],
          ),
          const SizedBox(height: V2Space.gap),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: AvailabilityPill(
                  availability: station.availability,
                  freshness: station.freshness,
                  lastReportedAgeLabel: station.lastReportedAgeLabel,
                ),
              ),
              const SizedBox(width: V2Space.sm),
              Flexible(
                child: Text(
                  priceLabel,
                  textAlign: TextAlign.end,
                  style: withTabularFigures(
                    tt.titleMedium!.copyWith(
                      color: station.pricePerKwhInr != null ? c.text : c.muted,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (footer != null) ...[
            const SizedBox(height: V2Space.gap),
            const ReceiptDivider(),
            const SizedBox(height: 2),
            footer!,
          ],
        ],
      ),
    );
  }
}
