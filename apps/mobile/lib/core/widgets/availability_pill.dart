import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../domain/charging_models.dart';
import '../theme/app_tokens.dart';

/// Availability & freshness readout — strictly separate from compatibility.
/// Invariant: ALWAYS includes freshness/update time when known; stale or
/// unknown (or missing update timestamp) is NEVER green (accent).
class AvailabilityPill extends StatelessWidget {
  const AvailabilityPill({
    super.key,
    required this.availability,
    required this.freshness,
    this.lastReportedAgeLabel,
  });

  final AvailabilityKind availability;
  final FreshnessKind freshness;
  final String? lastReportedAgeLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final l10n = AppLocalizations.of(context)!;

    final isLive = freshness == FreshnessKind.live;
    final hasAge =
        lastReportedAgeLabel != null && lastReportedAgeLabel!.trim().isNotEmpty;
    final isStale = freshness == FreshnessKind.outdated ||
        freshness == FreshnessKind.recentlyUpdated ||
        freshness == FreshnessKind.userReported;

    final (IconData icon, String label, Color fg) = switch (availability) {
      AvailabilityKind.available when isLive && hasAge => (
          Icons.bolt_rounded,
          l10n.availabilityUpdatedFormat(
            l10n.availabilityAvailableNow,
            lastReportedAgeLabel!,
          ),
          c.accent,
        ),
      AvailabilityKind.available when isLive => (
          Icons.schedule_rounded,
          l10n.availabilityUpdateTimeUnknown(l10n.availabilityAvailableNow),
          c.warning,
        ),
      AvailabilityKind.available when isStale && hasAge => (
          Icons.schedule_rounded,
          l10n.availabilityStaleFormat(
            l10n.availabilityStateAvailable,
            lastReportedAgeLabel!,
          ),
          c.warning,
        ),
      AvailabilityKind.available => (
          Icons.help_outline_rounded,
          l10n.availabilityUnknown,
          c.muted,
        ),
      AvailabilityKind.occupied => (
          Icons.timelapse_rounded,
          hasAge
              ? (isLive
                  ? l10n.availabilityUpdatedFormat(
                      l10n.availabilityOccupied,
                      lastReportedAgeLabel!,
                    )
                  : l10n.availabilityStaleFormat(
                      l10n.availabilityStateOccupied,
                      lastReportedAgeLabel!,
                    ))
              : l10n.availabilityUpdateTimeUnknown(l10n.availabilityOccupied),
          c.warning,
        ),
      AvailabilityKind.outOfOrder => (
          Icons.build_circle_outlined,
          hasAge
              ? l10n.availabilityUpdatedFormat(
                  l10n.availabilityOutOfOrder,
                  lastReportedAgeLabel!,
                )
              : l10n.availabilityUpdateTimeUnknown(l10n.availabilityOutOfOrder),
          c.error,
        ),
      AvailabilityKind.offline => (
          Icons.cloud_off_rounded,
          hasAge
              ? l10n.availabilityUpdatedFormat(
                  l10n.availabilityOffline,
                  lastReportedAgeLabel!,
                )
              : l10n.availabilityUpdateTimeUnknown(l10n.availabilityOffline),
          c.error,
        ),
      AvailabilityKind.unknown => (
          Icons.help_outline_rounded,
          l10n.availabilityUnknown,
          c.muted,
        ),
    };

    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: fg),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w500,
                  ),
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }
}
