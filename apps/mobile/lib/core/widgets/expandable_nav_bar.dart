import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_state.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_tokens.dart';
import 'app_buttons.dart';

/// UI_V2 floating rounded bottom navigation bar (`radius 32`, margin `20`).
/// Borderless opaque tonal `#1A1D20` capsule with subtle floating drop shadow.
class ExpandableNavBar extends StatefulWidget {
  const ExpandableNavBar({
    super.key,
    required this.selectedIndex,
    this.sessionOverride,
    this.onNavigate,
  });

  final int selectedIndex;
  final SessionState? sessionOverride;
  final ValueChanged<int>? onNavigate;

  @override
  State<ExpandableNavBar> createState() => _ExpandableNavBarState();
}

class _ExpandableNavBarState extends State<ExpandableNavBar> {
  bool _expanded = false;

  void _go(BuildContext context, int index) {
    if (widget.onNavigate != null) {
      widget.onNavigate!(index);
      return;
    }
    switch (index) {
      case 0:
        context.go('/home');
      case 1:
        context.go('/garage');
      case 2:
        context.go('/saved');
      case 3:
        context.go('/profile');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final vehicleLabel = widget.sessionOverride?.primaryVehicleLabel;

    final items = <(IconData, IconData, String)>[
      (Icons.explore_outlined, Icons.explore_rounded, l10n.homeNavExplore),
      (
        Icons.electric_car_outlined,
        Icons.electric_car_rounded,
        l10n.homeNavGarage,
      ),
      (
        Icons.bookmark_border_rounded,
        Icons.bookmark_rounded,
        l10n.homeNavSaved,
      ),
      (
        Icons.person_outline_rounded,
        Icons.person_rounded,
        l10n.homeNavProfile,
      ),
    ];

    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final width = MediaQuery.sizeOf(context).width;
    final compactTabs = textScale >= 1.5 && width < 360;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          V2Space.screenMargin,
          V2Space.xs,
          V2Space.screenMargin,
          V2Space.gap,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(V2Radii.sheet),
            boxShadow: V2Effects.floatingSurfaceShadow(),
          ),
          child: Material(
            color: c.card,
            borderRadius: BorderRadius.circular(V2Radii.sheet),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSize(
                  duration: context.evMotionDuration(V2Motion.durationMs),
                  curve: V2Motion.ease,
                  child: _expanded
                      ? Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(
                            V2Space.cardPadding,
                            V2Space.gap,
                            V2Space.cardPadding,
                            V2Space.xs,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.navQuickActiveEvLabel,
                                style: tt.bodySmall,
                              ),
                              const SizedBox(height: V2Space.xs),
                              InkWell(
                                onTap: () {
                                  setState(() => _expanded = false);
                                  context.push(
                                    vehicleLabel != null
                                        ? '/garage'
                                        : '/garage/add',
                                  );
                                },
                                borderRadius: BorderRadius.circular(V2Radii.tile),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minHeight: V2Space.minTouchTarget,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.electric_car_rounded,
                                        size: 20,
                                        color: c.accent,
                                      ),
                                      const SizedBox(width: V2Space.sm),
                                      Expanded(
                                        child: Text(
                                          vehicleLabel ?? l10n.addEvToCheckFit,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: tt.titleMedium,
                                        ),
                                      ),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        color: c.muted,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Row(
                    children: [
                      for (int i = 0; i < items.length; i++)
                        Expanded(
                          flex: compactTabs && i == widget.selectedIndex ? 2 : 1,
                          child: _NavTabButton(
                            icon: items[i].$1,
                            selectedIcon: items[i].$2,
                            label: items[i].$3,
                            selected: i == widget.selectedIndex,
                            compactLabel: compactTabs,
                            onTap: () {
                              if (_expanded) setState(() => _expanded = false);
                              _go(context, i);
                            },
                          ),
                        ),
                      AccessibleIconButton(
                        icon: _expanded
                            ? Icons.keyboard_arrow_down_rounded
                            : Icons.keyboard_arrow_up_rounded,
                        semanticLabel: _expanded
                            ? l10n.navCollapseTooltip
                            : l10n.navExpandTooltip,
                        color: _expanded ? c.accent : c.muted,
                        onPressed: () => setState(() => _expanded = !_expanded),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTabButton extends StatelessWidget {
  const _NavTabButton({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.compactLabel,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final bool compactLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final fg = selected ? c.accent : c.muted;
    final showLabel = !compactLabel || selected;

    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        excludeSemantics: true,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(V2Radii.pill),
          child: AnimatedContainer(
            duration: context.evMotionDuration(V2Motion.pressMs),
            curve: V2Motion.ease,
            constraints: const BoxConstraints(minHeight: V2Space.minTouchTarget),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? V2Effects.selectedTint(c.accent, c.raised) : null,
              borderRadius: BorderRadius.circular(V2Radii.pill),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(selected ? selectedIcon : icon, size: 20, color: fg),
                if (showLabel) ...[
                  const SizedBox(height: 2),
                  compactLabel
                      ? FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            label,
                            maxLines: 1,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  fontSize: 11,
                                  color: fg,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        )
                      : Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(
                                fontSize: 11,
                                color: fg,
                                fontWeight:
                                    selected ? FontWeight.w600 : FontWeight.w500,
                              ),
                        ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
