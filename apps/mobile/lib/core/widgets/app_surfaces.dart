import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// UI_V2 tonal surface card (`#1A1D20` or raised `#23272B`, radius 22, padding 18).
/// Strictly NO grey outlines; accent border + optional halo ONLY when [selected] is true.
class TonalCard extends StatelessWidget {
  const TonalCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(V2Space.cardPadding),
    this.radius = V2Radii.card,
    this.raised = false,
    this.selected = false,
    this.floatingShadow = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool raised;
  final bool selected;
  final bool floatingShadow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final base = raised ? c.raised : c.card;
    final bg = selected ? V2Effects.selectedTint(c.accent, base) : base;
    final borderRadius = BorderRadius.circular(radius);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: selected
            ? V2Effects.selectedHalo(c.accent)
            : (floatingShadow ? V2Effects.floatingSurfaceShadow() : null),
      ),
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: selected
              ? BorderSide(color: c.accent, width: 1.5)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: borderRadius,
                child: Padding(padding: padding, child: child),
              )
            : Padding(padding: padding, child: child),
      ),
    );
  }
}

/// UI_V2 stat tile (`#23272B`, radius 18, zero grey outline) for Garage specs
/// and Station details readouts (max kW, distance, battery kWh, AC/DC kW, connector).
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.iconColor,
    this.valueColor,
    this.backgroundColor,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? iconColor;
  final Color? valueColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: backgroundColor ?? c.raised,
        borderRadius: BorderRadius.circular(V2Radii.tile),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: V2Effects.tonalTint(iconColor ?? c.accent, c.card, alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 18, color: iconColor ?? c.accent),
            ),
            const SizedBox(width: V2Space.gap),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: tt.bodySmall?.copyWith(color: c.muted),
                  softWrap: true,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: withTabularFigures(
                    tt.titleMedium!.copyWith(
                      color: valueColor ?? c.text,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  softWrap: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Receipt-style line item for transparent pricing cards (Station details).
class ReceiptRow extends StatelessWidget {
  const ReceiptRow({
    super.key,
    required this.label,
    required this.value,
    this.emphasized = false,
    this.mutedValue = false,
  });

  final String label;
  final String value;
  final bool emphasized;
  final bool mutedValue;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(
              label,
              style: emphasized
                  ? tt.titleMedium?.copyWith(color: c.text)
                  : tt.bodySmall?.copyWith(color: c.muted, fontSize: 14),
            ),
          ),
          const SizedBox(width: V2Space.gap),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: withTabularFigures(
                (emphasized ? tt.headlineSmall! : tt.titleMedium!).copyWith(
                  color: mutedValue ? c.muted : c.text,
                  fontWeight: emphasized ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Subtle tonal hairline used only inside receipt-style pricing cards.
class ReceiptDivider extends StatelessWidget {
  const ReceiptDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(vertical: V2Space.sm),
      color: context.evColors.text.withValues(alpha: 0.08),
    );
  }
}

/// Smooth 200 ms slide-up + fade transition for marker-tap preview cards.
/// Respects system reduced-motion setting.
class SlideUpCard extends StatelessWidget {
  const SlideUpCard({
    super.key,
    required this.visible,
    required this.child,
  });

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final duration = context.evMotionDuration(V2Motion.durationMs);
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: V2Motion.ease,
      switchOutCurve: V2Motion.ease,
      transitionBuilder: (child, animation) {
        if (duration == Duration.zero) return child;
        final slide = Tween<Offset>(
          begin: const Offset(0, 0.14),
          end: Offset.zero,
        ).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: child),
        );
      },
      child: visible ? child : const SizedBox.shrink(),
    );
  }
}
