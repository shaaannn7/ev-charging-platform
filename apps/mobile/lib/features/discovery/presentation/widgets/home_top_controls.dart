import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_chips.dart';
import '../../../../l10n/app_localizations.dart';

/// UI_V2 floating top chrome for Home — NO solid header bar.
/// - Row 1: Floating tonal search pill + round filter icon button (48 dp).
/// - Row 2: One floating vehicle chip below (plus small dev-only "Sample" chip).
/// Respects 200% text on 320 dp via safe wrapping/constraints so the map stays visible.
class HomeTopControls extends StatelessWidget {
  const HomeTopControls({
    super.key,
    required this.vehicleLabel,
    required this.vehicleIsUnverified,
    required this.activeFilterCount,
    required this.showSampleChip,
    required this.searchController,
    required this.onVehicleTap,
    required this.onFilterTap,
    required this.onSearchChanged,
    required this.onClearSearch,
  });

  final String? vehicleLabel;
  final bool vehicleIsUnverified;
  final int activeFilterCount;
  final bool showSampleChip;
  final TextEditingController searchController;
  final VoidCallback onVehicleTap;
  final VoidCallback onFilterTap;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        V2Space.screenMargin,
        V2Space.sm,
        V2Space.screenMargin,
        V2Space.xs,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Floating search pill + round filter button
          Row(
            children: [
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(V2Radii.pill),
                    boxShadow: V2Effects.floatingSurfaceShadow(),
                  ),
                  child: Material(
                    color: c.card,
                    borderRadius: BorderRadius.circular(V2Radii.pill),
                    clipBehavior: Clip.antiAlias,
                    child: TextField(
                      controller: searchController,
                      onChanged: onSearchChanged,
                      textInputAction: TextInputAction.search,
                      style: tt.bodyMedium?.copyWith(color: c.text),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: c.card,
                        hintText: l10n.homeSearchHint,
                        hintStyle: tt.bodyMedium?.copyWith(color: c.muted),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: c.muted,
                        ),
                        suffixIcon: searchController.text.isNotEmpty
                            ? AccessibleIconButton(
                                icon: Icons.close_rounded,
                                semanticLabel: l10n.homeClearSearchTooltip,
                                color: c.muted,
                                onPressed: onClearSearch,
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(V2Radii.pill),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(V2Radii.pill),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(V2Radii.pill),
                          borderSide: BorderSide(color: c.accent, width: 1.5),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: V2Space.gap),
              RoundIconButton(
                icon: Icons.tune_rounded,
                backgroundColor: c.card,
                iconColor: activeFilterCount > 0 ? c.accent : c.text,
                badgeCount: activeFilterCount,
                elevatedShadow: true,
                semanticLabel: activeFilterCount > 0
                    ? l10n.filterCountSemanticFormat(
                        l10n.actionFilters,
                        activeFilterCount,
                      )
                    : l10n.actionFilters,
                onPressed: onFilterTap,
              ),
            ],
          ),
          const SizedBox(height: V2Space.sm),
          // Row 2: One vehicle chip below (+ compact dev-only "Sample" chip)
          Wrap(
            spacing: V2Space.sm,
            runSpacing: V2Space.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              VehicleChip(
                label: vehicleLabel ?? l10n.addEvToCheckFit,
                isUnverified: vehicleLabel != null && vehicleIsUnverified,
                unverifiedLabel: l10n.unverifiedSpecBadge,
                elevatedShadow: true,
                onTap: onVehicleTap,
              ),
              if (showSampleChip)
                SampleChip(tooltip: l10n.sampleDataTooltip),
            ],
          ),
        ],
      ),
    );
  }
}

/// Modal sheet to pick or enter a manual area name (tonal, zero grey outlines).
class SetLocationSheet extends StatefulWidget {
  const SetLocationSheet({
    super.key,
    required this.initialArea,
    required this.onApply,
  });

  final String? initialArea;
  final ValueChanged<String?> onApply;

  @override
  State<SetLocationSheet> createState() => _SetLocationSheetState();
}

class _SetLocationSheetState extends State<SetLocationSheet> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialArea ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          V2Space.screenMargin,
          0,
          V2Space.screenMargin,
          V2Space.cardPadding + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.homeSetLocationSheetTitle, style: tt.headlineSmall),
            const SizedBox(height: V2Space.gap),
            TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(hintText: l10n.homeSetLocationHint),
              onSubmitted: (v) {
                widget.onApply(v);
                Navigator.of(context).pop();
              },
            ),
            const SizedBox(height: V2Space.gap),
            Wrap(
              spacing: V2Space.sm,
              runSpacing: V2Space.sm,
              children: [
                PrimaryButton(
                  label: l10n.homeSetLocationApply,
                  onPressed: () {
                    widget.onApply(_controller.text);
                    Navigator.of(context).pop();
                  },
                ),
                SecondaryButton(
                  label: l10n.homeSetLocationClear,
                  onPressed: () {
                    widget.onApply(null);
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
