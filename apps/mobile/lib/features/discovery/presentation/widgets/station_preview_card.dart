import 'package:flutter/material.dart';

import '../../../../core/domain/charging_models.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_chips.dart';
import '../../../../core/widgets/availability_pill.dart';
import '../../../../core/widgets/compatibility_badge.dart';
import '../../../../core/widgets/vehicle_platform.dart';
import '../../../../l10n/app_localizations.dart';

/// UI_V2 floating marker-tap preview card:
/// - Unbranded charger thumbnail overlapping the top edge
/// - Distance chip + quiet close button
/// - Large station name (`28/700` Manrope — largest text on card)
/// - Address (falls back to operator name when absent; never fake coordinates)
/// - Three icon rows: max kW, availability with update age, price
/// - Connector chips
/// - Single green Navigate pill (+ subtle "Details" action)
class StationPreviewCard extends StatelessWidget {
  const StationPreviewCard({
    super.key,
    required this.station,
    required this.showCompatibility,
    required this.onNavigate,
    required this.onViewDetails,
    required this.onClose,
  });

  final StationCardData station;
  final bool showCompatibility;
  final VoidCallback onNavigate;
  final VoidCallback onViewDetails;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final width = MediaQuery.sizeOf(context).width;
    final compact = textScale >= 1.5 || width < 360;
    final veryLarge = textScale >= 1.8 && width < 360;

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
        : l10n.priceNotAvailable;

    final distanceLabel = l10n.distanceKmFormat(
      station.distanceKm.toStringAsFixed(1),
    );

    final subtitle = station.address ?? station.operatorName;

    final cardContent = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(V2Radii.card),
        boxShadow: V2Effects.floatingSurfaceShadow(),
      ),
      child: Material(
        color: c.card,
        borderRadius: BorderRadius.circular(V2Radii.card),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            V2Space.cardPadding,
            compact ? 14 : 14,
            V2Space.cardPadding,
            compact ? 14 : V2Space.cardPadding,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: leaves space for overlapping charger thumbnail on regular screens
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (!compact) const SizedBox(width: 82),
                  const Spacer(),
                  InfoPill(
                    icon: Icons.near_me_rounded,
                    label: distanceLabel,
                    toneColor: showCompatibility ? c.accent : c.text,
                    backgroundColor: c.raised,
                  ),
                  const SizedBox(width: V2Space.xs),
                  AccessibleIconButton(
                    icon: Icons.close_rounded,
                    semanticLabel: l10n.homePreviewCloseTooltip,
                    color: c.muted,
                    onPressed: onClose,
                  ),
                ],
              ),
              SizedBox(height: compact ? 2 : 10),
              // Large station name (largest text on screen) + address
              GestureDetector(
                onTap: onViewDetails,
                behavior: HitTestBehavior.opaque,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.name,
                      style: veryLarge
                          ? tt.headlineSmall?.copyWith(fontSize: 19)
                          : (compact
                              ? tt.displaySmall?.copyWith(fontSize: 22)
                              : tt.displaySmall),
                      softWrap: true,
                    ),
                    if (subtitle != null && subtitle.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: tt.bodySmall?.copyWith(color: c.muted),
                        softWrap: true,
                      ),
                    ],
                  ],
                ),
              ),
              if (showCompatibility) ...[
                const SizedBox(height: 10),
                CompatibilityBadge(verdict: station.verdict),
              ],
              SizedBox(height: compact ? 10 : 14),
              // Three icon rows: max kW, availability + update age, price
              _IconMetricRow(
                icon: Icons.bolt_rounded,
                iconColor: showCompatibility ? c.accent : c.muted,
                text: powerLabel,
                textColor: station.maxPowerKw != null ? c.text : c.muted,
              ),
              const SizedBox(height: 8),
              AvailabilityPill(
                availability: station.availability,
                freshness: station.freshness,
                lastReportedAgeLabel: station.lastReportedAgeLabel,
              ),
              const SizedBox(height: 8),
              _IconMetricRow(
                icon: Icons.payments_outlined,
                iconColor: station.pricePerKwhInr != null ? c.text : c.muted,
                text: priceLabel,
                textColor: station.pricePerKwhInr != null ? c.text : c.muted,
              ),
              if (station.connectorLabels.isNotEmpty) ...[
                const SizedBox(height: V2Space.gap),
                Wrap(
                  spacing: V2Space.sm,
                  runSpacing: V2Space.sm,
                  children: [
                    for (final connector in station.connectorLabels)
                      InfoPill(
                        icon: Icons.ev_station_rounded,
                        label: connector,
                        backgroundColor: c.raised,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              // One clear green primary action (Navigate pill) + quiet Details link
              if (compact)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PrimaryButton(
                      label: l10n.actionNavigate,
                      icon: Icons.directions_rounded,
                      expand: true,
                      onPressed: onNavigate,
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: TextButton(
                        onPressed: onViewDetails,
                        child: Text(l10n.homePreviewViewDetailsCta),
                      ),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        label: l10n.actionNavigate,
                        icon: Icons.directions_rounded,
                        expand: true,
                        onPressed: onNavigate,
                      ),
                    ),
                    const SizedBox(width: V2Space.sm),
                    TextButton(
                      onPressed: onViewDetails,
                      child: Text(
                        l10n.homePreviewViewDetailsCta,
                        style: tt.labelLarge?.copyWith(color: c.text),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );

    if (compact) return cardContent;

    return Padding(
      padding: const EdgeInsets.only(top: 34),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          cardContent,
          Positioned(
            left: V2Space.cardPadding,
            top: -34,
            child: GestureDetector(
              onTap: onViewDetails,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(V2Radii.tile),
                  boxShadow: V2Effects.floatingSurfaceShadow(),
                ),
                child: Container(
                  width: 72,
                  height: 84,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: c.raised,
                    borderRadius: BorderRadius.circular(V2Radii.tile),
                  ),
                  child: const EvRenderImage(
                    asset: EvAsset.charger,
                    semanticLabel: 'EV charging station pedestal',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconMetricRow extends StatelessWidget {
  const _IconMetricRow({
    required this.icon,
    required this.iconColor,
    required this.text,
    required this.textColor,
  });

  final IconData icon;
  final Color iconColor;
  final String text;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: withTabularFigures(
              Theme.of(context).textTheme.labelMedium!.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w500,
                  ),
            ),
            softWrap: true,
          ),
        ),
      ],
    );
  }
}
