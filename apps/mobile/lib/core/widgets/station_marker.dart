import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../domain/charging_models.dart';
import '../theme/app_tokens.dart';

/// UI_V2 map markers and callout pills.
/// - Zero grey outlines; accent border + halo ONLY when selected.
/// - Pins differ by ICON + COLOR (never color alone):
///   - fits & fresh:  green check (`#3DF07A`)
///   - conditional (or stale compatible): amber `!` (`#F5B95C`)
///   - won't fit:     red `×` (`#F07878`)
///   - unknown:       grey `?` (`#9AA0A6`)
///   - no vehicle:    neutral raised circle + station icon (`#23272B`)
/// - When [name] is supplied, shows callout beside the pin: `name`, `distance`, `kW`.
/// - When [isSelected] is true: subtle green tint, accent border, and faint green halo.
class StationMapMarker extends StatelessWidget {
  const StationMapMarker({
    super.key,
    required this.verdict,
    required this.semanticLabel,
    this.name,
    this.distanceLabel,
    this.powerLabel,
    this.showCompatibility = true,
    this.availabilityFresh,
    this.isSelected = false,
    this.maxWidth = 196,
    this.onTap,
  });

  final CompatibilityVerdict verdict;
  final String semanticLabel;
  final String? name;
  final String? distanceLabel;
  final String? powerLabel;

  /// False when no EV is selected — never renders fit verdict color or icon.
  final bool showCompatibility;

  /// When explicitly false on a compatible station (stale/unknown availability),
  /// downgrades the pin from green check so stale/unknown stations are never green.
  final bool? availabilityFresh;
  final bool isSelected;
  final double maxWidth;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;

    final effectiveVerdict = (!showCompatibility)
        ? null
        : (verdict == CompatibilityVerdict.compatible &&
                availabilityFresh == false)
            ? CompatibilityVerdict.conditional
            : verdict;

    final (Color fill, Color fg, IconData icon) = switch (effectiveVerdict) {
      null => (c.raised, c.text, Icons.ev_station_rounded),
      CompatibilityVerdict.compatible => (
          c.accent,
          c.onAccent,
          Icons.check_rounded,
        ),
      CompatibilityVerdict.conditional => (
          c.warning,
          c.onWarning,
          Icons.priority_high_rounded,
        ),
      CompatibilityVerdict.incompatible => (
          c.error,
          c.onError,
          Icons.close_rounded,
        ),
      CompatibilityVerdict.unknown => (
          c.raised,
          c.muted,
          Icons.question_mark_rounded,
        ),
    };

    final pinSize = name != null ? 30.0 : 38.0;
    final iconSize = name != null ? 16.0 : 20.0;

    final Widget pin = DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: isSelected
            ? V2Effects.selectedHalo(c.accent)
            : V2Effects.floatingSurfaceShadow(),
      ),
      child: Container(
        width: pinSize,
        height: pinSize,
        decoration: BoxDecoration(
          color: fill,
          shape: BoxShape.circle,
          border: isSelected && effectiveVerdict == null
              ? Border.all(color: c.accent, width: 1.5)
              : null,
        ),
        child: Icon(icon, size: iconSize, color: fg),
      ),
    );

    final Widget body;
    if (name != null) {
      final metaParts = <String>[
        if (distanceLabel != null && distanceLabel!.isNotEmpty) distanceLabel!,
        if (powerLabel != null && powerLabel!.isNotEmpty) powerLabel!,
      ];
      final bg = isSelected ? V2Effects.selectedTint(c.accent, c.card) : c.card;

      body = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          pin,
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: isSelected
                    ? V2Effects.selectedHalo(c.accent)
                    : V2Effects.floatingSurfaceShadow(),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(16),
                  border: isSelected
                      ? Border.all(color: c.accent, width: 1.5)
                      : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.labelMedium?.copyWith(
                        color: c.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (metaParts.isNotEmpty)
                      Text(
                        metaParts.join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: withTabularFigures(
                          tt.bodySmall!.copyWith(
                            fontSize: 12,
                            color: isSelected ? c.accent : c.muted,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    } else {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          pin,
          if (powerLabel != null) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(V2Radii.pill),
              ),
              child: Text(
                powerLabel!,
                style: withTabularFigures(
                  tt.labelMedium!.copyWith(fontSize: 12, color: c.text),
                ),
              ),
            ),
          ],
        ],
      );
    }

    return Semantics(
      button: onTap != null,
      selected: isSelected,
      excludeSemantics: true,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: V2Space.minTouchTarget,
            minHeight: V2Space.minTouchTarget,
          ),
          child: Center(child: body),
        ),
      ),
    );
  }
}

/// Clustered marker with tabular station count and subtle tonal ring.
class StationClusterMarker extends StatelessWidget {
  const StationClusterMarker({
    super.key,
    required this.count,
    required this.dominantVerdict,
    this.showCompatibility = true,
    this.onTap,
  });

  final int count;
  final CompatibilityVerdict dominantVerdict;
  final bool showCompatibility;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final tint = !showCompatibility
        ? c.muted
        : switch (dominantVerdict) {
            CompatibilityVerdict.compatible => c.accent,
            CompatibilityVerdict.conditional => c.warning,
            CompatibilityVerdict.incompatible => c.error,
            CompatibilityVerdict.unknown => c.muted,
          };

    return Semantics(
      button: onTap != null,
      excludeSemantics: true,
      label: AppLocalizations.of(context)!.clusterMarkerSemanticFormat(count),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: V2Space.minTouchTarget,
            minHeight: V2Space.minTouchTarget,
          ),
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: V2Effects.floatingSurfaceShadow(),
              ),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: V2Effects.tonalTint(tint, c.card, alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$count',
                  style: withTabularFigures(
                    Theme.of(context)
                        .textTheme
                        .titleMedium!
                        .copyWith(color: tint, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
