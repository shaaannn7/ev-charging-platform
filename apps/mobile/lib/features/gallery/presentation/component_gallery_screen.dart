import 'package:flutter/material.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_chips.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/availability_pill.dart';
import '../../../core/widgets/compatibility_badge.dart';
import '../../../core/widgets/expandable_nav_bar.dart';
import '../../../core/widgets/sample_data_banner.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/station_card.dart';
import '../../../core/widgets/station_marker.dart';
import '../../../core/widgets/vehicle_platform.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/gallery_models.dart';

/// UI_V2 Step 1 Component Gallery.
/// Showcases tokens, Manrope type scale, unbranded transparent 3D renders,
/// buttons, chips, badges, availability pills, callout pins, stat tiles,
/// tonal cards, floating nav capsule, and all 9 data states.
class ComponentGalleryScreen extends StatefulWidget {
  const ComponentGalleryScreen({super.key, required this.repository});

  final GalleryPreviewRepository repository;

  @override
  State<ComponentGalleryScreen> createState() => _ComponentGalleryScreenState();
}

class _ComponentGalleryScreenState extends State<ComponentGalleryScreen> {
  ScreenDataState _selectedState = ScreenDataState.empty;
  int _activeFilterCount = 2;
  int _selectedNavIndex = 0;
  bool _savedSelected = false;
  EvAsset _selectedAsset = EvAsset.compact;

  void _showPreviewNotice(
    BuildContext context,
    AppLocalizations l10n,
    String action,
  ) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.galleryPreviewNoticeFormat(action)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final stations = widget.repository.getSampleStations();

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            V2Space.screenMargin,
            V2Space.gap,
            V2Space.screenMargin,
            24,
          ),
          children: [
            Row(
              children: [
                RoundIconButton(
                  icon: Icons.arrow_back_rounded,
                  semanticLabel:
                      MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      _showPreviewNotice(
                        context,
                        l10n,
                        MaterialLocalizations.of(context).backButtonTooltip,
                      );
                    }
                  },
                ),
                const SizedBox(width: V2Space.gap),
                Expanded(
                  child: Text(
                    l10n.galleryTitle,
                    style: tt.displaySmall,
                    softWrap: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: V2Space.gap),
            if (widget.repository.isSampleData) ...[
              const SampleDataBanner(),
              const SizedBox(height: V2Space.gap),
            ],
            Text(l10n.gallerySubtitle, style: tt.bodySmall),
            const SizedBox(height: V2Space.xl),

            // 1. Studio renders on faint green ring platform
            const _SectionHeader(title: 'Renders & Platform'),
            TonalCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VehiclePlatformStage(
                    asset: _selectedAsset,
                    semanticLabel: _assetLabel(_selectedAsset),
                    height: 196,
                    showRing: _selectedAsset != EvAsset.charger,
                  ),
                  const SizedBox(height: V2Space.gap),
                  Wrap(
                    spacing: V2Space.sm,
                    runSpacing: V2Space.sm,
                    children: [
                      for (final asset in EvAsset.values)
                        Semantics(
                          button: true,
                          selected: _selectedAsset == asset,
                          label: _assetLabel(asset),
                          excludeSemantics: true,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(V2Radii.pill),
                            onTap: () => setState(() => _selectedAsset = asset),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: V2Space.minTouchTarget,
                              ),
                              child: Center(
                                widthFactor: 1.0,
                                child: InfoPill(
                                  label: _assetLabel(asset),
                                  selected: _selectedAsset == asset,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: V2Space.xl),

            // 2. Color swatches & Manrope type scale
            const _SectionHeader(title: 'Tokens & Manrope'),
            TonalCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: c.bg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _ColorSwatch(
                            label: 'bg',
                            color: c.bg,
                            subtleRing: true,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(child: _ColorSwatch(label: 'card', color: c.card)),
                        const SizedBox(width: 6),
                        Expanded(child: _ColorSwatch(label: 'raised', color: c.raised)),
                        const SizedBox(width: 6),
                        Expanded(child: _ColorSwatch(label: 'accent', color: c.accent)),
                        const SizedBox(width: 6),
                        Expanded(child: _ColorSwatch(label: 'warn', color: c.warning)),
                        const SizedBox(width: 6),
                        Expanded(child: _ColorSwatch(label: 'error', color: c.error)),
                      ],
                    ),
                  ),
                  const SizedBox(height: V2Space.lg),
                  Text('Name 28 / 700', style: tt.displaySmall),
                  const SizedBox(height: 6),
                  Text('Title 18 / 600', style: tt.headlineSmall),
                  const SizedBox(height: 6),
                  Text(
                    'Value 16 / 600 · 50 kW · ₹18/kWh',
                    style: withTabularFigures(tt.titleMedium!),
                  ),
                  const SizedBox(height: 6),
                  Text('Label 13 / 500 · नज़दीकी चार्जर', style: tt.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: V2Space.xl),

            // 3. Buttons
            _SectionHeader(title: l10n.gallerySectionButtons),
            TonalCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PrimaryButton(
                    label: l10n.actionNavigate,
                    icon: Icons.directions_rounded,
                    expand: true,
                    onPressed: () =>
                        _showPreviewNotice(context, l10n, l10n.actionNavigate),
                  ),
                  const SizedBox(height: V2Space.gap),
                  Wrap(
                    spacing: V2Space.sm,
                    runSpacing: V2Space.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SecondaryButton(
                        label: l10n.actionSave,
                        icon: Icons.bookmark_border_rounded,
                        onPressed: () =>
                            _showPreviewNotice(context, l10n, l10n.actionSave),
                      ),
                      RoundIconButton(
                        icon: _savedSelected
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        selected: _savedSelected,
                        semanticLabel: l10n.actionSave,
                        onPressed: () =>
                            setState(() => _savedSelected = !_savedSelected),
                      ),
                      RoundIconButton(
                        icon: Icons.flag_outlined,
                        semanticLabel: l10n.actionReport,
                        onPressed: () =>
                            _showPreviewNotice(context, l10n, l10n.actionReport),
                      ),
                      RoundIconButton(
                        icon: Icons.tune_rounded,
                        badgeCount: _activeFilterCount,
                        semanticLabel: l10n.actionFilters,
                        onPressed: () => setState(
                          () => _activeFilterCount = (_activeFilterCount + 1) % 4,
                        ),
                      ),
                      AccessibleIconButton(
                        icon: Icons.my_location_rounded,
                        semanticLabel: l10n.galleryRecenterTooltip,
                        onPressed: () => _showPreviewNotice(
                          context,
                          l10n,
                          l10n.galleryRecenterTooltip,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: V2Space.xl),

            // 4. Stat tiles & receipt row
            const _SectionHeader(title: 'Tiles & Receipt'),
            const Row(
              children: [
                Expanded(
                  child: StatTile(
                    icon: Icons.bolt_rounded,
                    label: 'Max power',
                    value: '60 kW',
                  ),
                ),
                SizedBox(width: V2Space.gap),
                Expanded(
                  child: StatTile(
                    icon: Icons.near_me_rounded,
                    label: 'Distance',
                    value: '1.6 km',
                  ),
                ),
              ],
            ),
            const SizedBox(height: V2Space.gap),
            const TonalCard(
              child: Column(
                children: [
                  ReceiptRow(label: 'Energy tariff', value: '₹18/kWh'),
                  ReceiptRow(
                    label: 'Idle fee',
                    value: 'Not available',
                    mutedValue: true,
                  ),
                  ReceiptDivider(),
                  ReceiptRow(
                    label: 'Per kWh total',
                    value: '₹18',
                    emphasized: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: V2Space.xl),

            // 5. Badges & Availability
            _SectionHeader(title: l10n.gallerySectionBadges),
            const Wrap(
              spacing: V2Space.sm,
              runSpacing: V2Space.sm,
              children: [
                CompatibilityBadge(verdict: CompatibilityVerdict.compatible),
                CompatibilityBadge(verdict: CompatibilityVerdict.conditional),
                CompatibilityBadge(verdict: CompatibilityVerdict.incompatible),
                CompatibilityBadge(verdict: CompatibilityVerdict.unknown),
              ],
            ),
            const SizedBox(height: V2Space.xl),

            _SectionHeader(title: l10n.gallerySectionAvailability),
            TonalCard(
              child: Wrap(
                spacing: V2Space.lg,
                runSpacing: V2Space.gap,
                children: [
                  AvailabilityPill(
                    availability: AvailabilityKind.available,
                    freshness: FreshnessKind.live,
                    lastReportedAgeLabel: l10n.galleryLiveAgeSample,
                  ),
                  AvailabilityPill(
                    availability: AvailabilityKind.available,
                    freshness: FreshnessKind.outdated,
                    lastReportedAgeLabel: l10n.galleryStaleAgeSample,
                  ),
                  AvailabilityPill(
                    availability: AvailabilityKind.occupied,
                    freshness: FreshnessKind.live,
                    lastReportedAgeLabel: l10n.galleryLiveAgeSample,
                  ),
                  AvailabilityPill(
                    availability: AvailabilityKind.outOfOrder,
                    freshness: FreshnessKind.live,
                    lastReportedAgeLabel: l10n.galleryLiveAgeSample,
                  ),
                  const AvailabilityPill(
                    availability: AvailabilityKind.unknown,
                    freshness: FreshnessKind.unverified,
                  ),
                ],
              ),
            ),
            const SizedBox(height: V2Space.xl),

            // 6. Chips
            _SectionHeader(title: l10n.gallerySectionChips),
            Wrap(
              spacing: V2Space.sm,
              runSpacing: V2Space.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilterCountChip(
                  label: l10n.actionFilters,
                  activeCount: _activeFilterCount,
                  onTap: () => setState(
                    () => _activeFilterCount = (_activeFilterCount + 1) % 4,
                  ),
                ),
                VehicleChip(
                  label: l10n.addEvToCheckFit,
                  onTap: () =>
                      _showPreviewNotice(context, l10n, l10n.addEvToCheckFit),
                ),
                VehicleChip(
                  label: l10n.gallerySampleVehicleLabel,
                  isUnverified: true,
                  unverifiedLabel: l10n.unverifiedSpecBadge,
                  onTap: () => _showPreviewNotice(
                    context,
                    l10n,
                    l10n.gallerySampleVehicleLabel,
                  ),
                ),
                InfoPill(label: l10n.fastChargingDc),
                InfoPill(label: l10n.standardChargingAc),
                const SampleChip(),
              ],
            ),
            const SizedBox(height: V2Space.xl),

            // 7. Map pins & callouts
            _SectionHeader(title: l10n.gallerySectionMarkers),
            Wrap(
              spacing: V2Space.gap,
              runSpacing: V2Space.gap,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StationMapMarker(
                  verdict: CompatibilityVerdict.compatible,
                  availabilityFresh: true,
                  name: 'North Hub',
                  distanceLabel: '1.6 km',
                  powerLabel: '50 kW',
                  isSelected: true,
                  semanticLabel: l10n.galleryMarkerCompatibleLabel,
                ),
                StationMapMarker(
                  verdict: CompatibilityVerdict.conditional,
                  name: 'Market AC',
                  distanceLabel: '2.4 km',
                  powerLabel: '7 kW',
                  semanticLabel: l10n.galleryMarkerConditionalLabel,
                ),
                StationMapMarker(
                  verdict: CompatibilityVerdict.incompatible,
                  semanticLabel: l10n.galleryMarkerIncompatibleLabel,
                ),
                StationMapMarker(
                  verdict: CompatibilityVerdict.unknown,
                  semanticLabel: l10n.galleryMarkerUnknownLabel,
                ),
                StationMapMarker(
                  verdict: CompatibilityVerdict.compatible,
                  showCompatibility: false,
                  powerLabel: '30 kW',
                  semanticLabel: 'Station without vehicle selected',
                ),
                const StationClusterMarker(
                  count: 12,
                  dominantVerdict: CompatibilityVerdict.compatible,
                ),
              ],
            ),
            const SizedBox(height: V2Space.xl),

            // 8. Station cards
            _SectionHeader(title: l10n.gallerySectionCards),
            for (final station in stations) ...[
              StationCard(
                key: ValueKey(station.id),
                station: station,
                onTap: () => _showPreviewNotice(context, l10n, station.name),
              ),
              const SizedBox(height: V2Space.gap),
            ],
            const SizedBox(height: V2Space.lg),

            // 9. Floating bottom nav preview
            const _SectionHeader(title: 'Floating Navigation'),
            ExpandableNavBar(
              selectedIndex: _selectedNavIndex,
              onNavigate: (i) => setState(() => _selectedNavIndex = i),
            ),
            const SizedBox(height: V2Space.xl),

            // 10. All 9 data states
            _SectionHeader(title: l10n.gallerySectionStates),
            Text(l10n.galleryStateSwitcherLabel, style: tt.bodySmall),
            const SizedBox(height: V2Space.sm),
            Wrap(
              spacing: V2Space.sm,
              runSpacing: V2Space.sm,
              children: [
                for (final s in ScreenDataState.values)
                  ChoiceChip(
                    label: Text(s.name),
                    selected: _selectedState == s,
                    onSelected: (_) => setState(() => _selectedState = s),
                  ),
              ],
            ),
            const SizedBox(height: V2Space.gap),
            AnimatedSwitcher(
              duration: context.evMotionDuration(V2Motion.durationMs),
              child: DataStateView(
                key: ValueKey(_selectedState),
                state: _selectedState,
                onRetry: () =>
                    setState(() => _selectedState = ScreenDataState.retrying),
                onSearchManually: () =>
                    setState(() => _selectedState = ScreenDataState.success),
                onOpenSettings: () =>
                    _showPreviewNotice(context, l10n, l10n.actionOpenSettings),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _assetLabel(EvAsset asset) => switch (asset) {
        EvAsset.compact => 'Compact EV',
        EvAsset.scooter => 'E-Scooter',
        EvAsset.rickshaw => 'E-Rickshaw',
        EvAsset.charger => 'Charger',
      };
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: V2Space.gap),
      child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    required this.label,
    required this.color,
    this.subtleRing = false,
  });

  final String label;
  final Color color;
  final bool subtleRing;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          height: 28,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
            border: subtleRing
                ? Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                    width: 1,
                  )
                : null,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, maxLines: 1, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}
