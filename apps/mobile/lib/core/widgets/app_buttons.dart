import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Subtle tactile press feedback (scale 0.97 on press, GPU transform only).
/// Respects system reduced-motion setting (`MediaQuery.disableAnimationsOf`).
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.enabled,
    required this.child,
  });

  final bool enabled;
  final Widget child;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!widget.enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: (_pressed && !disableAnim) ? 0.97 : 1.0,
        duration: context.evMotionDuration(V2Motion.pressMs),
        curve: V2Motion.ease,
        child: widget.child,
      ),
    );
  }
}

/// UI_V2 Primary CTA — fully rounded pill with subtle `#3DF07A` green gradient
/// and `#07130B` ink. Minimum 48 dp height, reduced-motion safe press feedback.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
    this.pill = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;
  final bool pill;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final enabled = onPressed != null;
    final fg = enabled ? c.onAccent : c.muted;
    final tt = Theme.of(context).textTheme;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final compactPad = textScale >= 1.5;

    final content = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compactPad ? 14 : 22,
        vertical: 13,
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 19, color: fg),
            SizedBox(width: compactPad ? 6 : V2Space.sm),
          ],
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: tt.labelLarge?.copyWith(color: fg),
              ),
            ),
          ),
        ],
      ),
    );

    final Widget button = Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Material(
        color: Colors.transparent,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            gradient: enabled ? V2Effects.accentGradient : null,
            color: enabled ? null : c.raised,
          ),
          child: InkWell(
            onTap: onPressed,
            customBorder: const StadiumBorder(),
            splashColor: c.onAccent.withValues(alpha: 0.12),
            highlightColor: c.onAccent.withValues(alpha: 0.06),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: V2Space.minTouchTarget,
                minHeight: V2Space.minTouchTarget,
              ),
              child: content,
            ),
          ),
        ),
      ),
    );

    final sized = expand ? SizedBox(width: double.infinity, child: button) : button;
    return PressableScale(enabled: enabled, child: sized);
  }
}

/// UI_V2 Secondary action — fully rounded borderless tonal pill (`#23272B`).
/// Zero grey outline per UI_V2.md.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
    this.pill = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;
  final bool pill;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final enabled = onPressed != null;
    final fg = enabled ? c.text : c.muted;

    final button = OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: c.raised,
        foregroundColor: fg,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        minimumSize: const Size(V2Space.minTouchTarget, V2Space.minTouchTarget),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: fg),
            const SizedBox(width: V2Space.sm),
          ],
          Flexible(
            child: Text(label, textAlign: TextAlign.center),
          ),
        ],
      ),
    );

    final sized = expand ? SizedBox(width: double.infinity, child: button) : button;
    return PressableScale(enabled: enabled, child: sized);
  }
}

/// UI_V2 48 dp circular tonal button (back, filter, save, report).
/// Borderless by default; shows accent border ONLY when [selected] is true.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.selected = false,
    this.backgroundColor,
    this.iconColor,
    this.badgeCount = 0,
    this.size = V2Space.minTouchTarget,
    this.elevatedShadow = false,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool selected;
  final Color? backgroundColor;
  final Color? iconColor;
  final int badgeCount;
  final double size;
  final bool elevatedShadow;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final bg = selected
        ? V2Effects.selectedTint(c.accent, c.raised)
        : (backgroundColor ?? c.raised);
    final fg = selected ? c.accent : (iconColor ?? c.text);
    final clampedSize = size < V2Space.minTouchTarget ? V2Space.minTouchTarget : size;

    final circle = DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: elevatedShadow ? V2Effects.floatingSurfaceShadow() : null,
      ),
      child: Material(
        color: bg,
        shape: CircleBorder(
          side: selected
              ? BorderSide(color: c.accent, width: 1.5)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: clampedSize,
            height: clampedSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, size: 22, color: fg),
                if (badgeCount > 0)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: c.accent,
                        borderRadius: BorderRadius.circular(V2Radii.pill),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$badgeCount',
                        style: withTabularFigures(
                          Theme.of(context).textTheme.labelMedium!.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: c.onAccent,
                                height: 1.0,
                              ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    return Tooltip(
      message: semanticLabel,
      child: Semantics(
        button: true,
        selected: selected,
        label: semanticLabel,
        excludeSemantics: true,
        child: PressableScale(enabled: onPressed != null, child: circle),
      ),
    );
  }
}

/// 48 dp icon button with mandatory TalkBack label.
class AccessibleIconButton extends StatelessWidget {
  const AccessibleIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.color,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: IconButton(
        tooltip: semanticLabel,
        constraints: const BoxConstraints(
          minWidth: V2Space.minTouchTarget,
          minHeight: V2Space.minTouchTarget,
        ),
        icon: Icon(icon, color: color ?? context.evColors.text),
        onPressed: onPressed,
      ),
    );
  }
}
