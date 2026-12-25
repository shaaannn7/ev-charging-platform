import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_tokens.dart';

/// UI_V2 borderless filter pill chip with optional active-count badge and 48 dp target.
/// Accent fill + gradient ONLY when filters are active.
class FilterCountChip extends StatelessWidget {
  const FilterCountChip({
    super.key,
    required this.label,
    required this.activeCount,
    required this.onTap,
  });

  final String label;
  final int activeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final l10n = AppLocalizations.of(context)!;
    final hasFilters = activeCount > 0;

    return Semantics(
      button: true,
      selected: hasFilters,
      label: hasFilters
          ? l10n.filterCountSemanticFormat(label, activeCount)
          : label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            gradient: hasFilters ? V2Effects.accentGradient : null,
            color: hasFilters ? null : c.raised,
          ),
          child: InkWell(
            onTap: onTap,
            customBorder: const StadiumBorder(),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: V2Space.minTouchTarget),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.tune_rounded,
                      size: 18,
                      color: hasFilters ? c.onAccent : c.text,
                    ),
                    const SizedBox(width: V2Space.sm),
                    Flexible(
                      child: Text(
                        hasFilters ? '$label ($activeCount)' : label,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: hasFilters ? c.onAccent : c.text,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// UI_V2 borderless floating vehicle selector chip (handles "no vehicle" prompt).
class VehicleChip extends StatelessWidget {
  const VehicleChip({
    super.key,
    required this.label,
    required this.onTap,
    this.isUnverified = false,
    this.unverifiedLabel,
    this.elevatedShadow = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isUnverified;
  final String? unverifiedLabel;
  final bool elevatedShadow;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final l10n = AppLocalizations.of(context)!;
    final resolvedUnverified = unverifiedLabel ?? l10n.unverifiedSpecBadge;

    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final stackText = isUnverified &&
        (textScale >= 1.5 || MediaQuery.sizeOf(context).width < 360);

    return Semantics(
      button: true,
      label: isUnverified ? '$label, $resolvedUnverified' : label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(V2Radii.pill),
          boxShadow: elevatedShadow ? V2Effects.floatingSurfaceShadow() : null,
        ),
        child: Material(
          color: c.card,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: const StadiumBorder(),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: V2Space.minTouchTarget),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.electric_car_rounded, size: 18, color: c.accent),
                    const SizedBox(width: V2Space.sm),
                    if (stackText)
                      Flexible(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              label,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: c.text,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            Text(
                              resolvedUnverified,
                              maxLines: 1,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: c.warning,
                                    fontSize: 11,
                                  ),
                            ),
                          ],
                        ),
                      )
                    else ...[
                      Flexible(
                        child: Text(
                          label,
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: c.text,
                                    fontWeight: FontWeight.w600,
                                  ),
                          softWrap: true,
                        ),
                      ),
                      if (isUnverified) ...[
                        const SizedBox(width: 6),
                        Text(
                          resolvedUnverified,
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: c.warning,
                                    fontSize: 12,
                                  ),
                        ),
                      ],
                    ],
                    const SizedBox(width: 4),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: c.muted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Borderless tonal pill for connector types, distance, or metadata tags.
class InfoPill extends StatelessWidget {
  const InfoPill({
    super.key,
    required this.label,
    this.icon,
    this.toneColor,
    this.backgroundColor,
    this.selected = false,
  });

  final String label;
  final IconData? icon;
  final Color? toneColor;
  final Color? backgroundColor;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final fg = selected ? c.accent : (toneColor ?? c.text);
    final bg = selected
        ? V2Effects.selectedTint(c.accent, c.raised)
        : (backgroundColor ?? c.raised);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(V2Radii.pill),
        border: selected ? Border.all(color: c.accent, width: 1.25) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: fg,
                    fontWeight: (toneColor != null || selected)
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small dev-only "Sample" chip per UI_V2.md:
/// "Sample data stays dev-only, marked by a small 'Sample' chip."
class SampleChip extends StatelessWidget {
  const SampleChip({
    super.key,
    this.label = 'Sample',
    this.tooltip,
  });

  final String label;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: V2Effects.tonalTint(c.warning, c.card, alpha: 0.16),
        borderRadius: BorderRadius.circular(V2Radii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.science_outlined, size: 13, color: c.warning),
          const SizedBox(width: 4),
          Text(
            label,
            maxLines: 1,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: c.warning,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
    if (tooltip == null) return chip;
    return Tooltip(message: tooltip!, child: chip);
  }
}
