import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/domain/charging_models.dart';
import '../../../core/map_adapter.dart';
import '../../../core/services/device_location_service.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/expandable_nav_bar.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/station_card.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/auth_state.dart';
import '../application/discovery_controller.dart';
import 'widgets/home_top_controls.dart';
import 'widgets/station_filters_sheet.dart';
import 'widgets/station_preview_card.dart';

/// UI_V2 Home Discovery screen:
/// - Full-bleed dark vector map edge-to-edge including under the status bar.
/// - Floating search pill + round filter button + single vehicle chip below.
/// - Callout pills beside pins (`name`, `distance`, `kW`); selected green tint/border/halo.
/// - Marker tap slides up [StationPreviewCard] with overlapping charger thumbnail.
/// - Nothing selected shows collapsed tonal "nearby chargers" sheet (`r=32`).
/// - Floating rounded bottom navigation capsule (`extendBody: true`).
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({
    super.key,
    this.debugStateOverride,
    this.initialSelectedStationId,
    this.onOpenStation,
    this.onAddVehicle,
    this.onOpenSettings,
  });

  /// Strictly passed from dev flavor wrapper; always null in release builds.
  final ScreenDataState? debugStateOverride;

  /// Optional initial selection (used in golden tests and deep links).
  final String? initialSelectedStationId;
  final ValueChanged<String>? onOpenStation;
  final VoidCallback? onAddVehicle;
  final VoidCallback? onOpenSettings;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  late String? _selectedStationId = widget.initialSelectedStationId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(discoveryControllerProvider.notifier).locateAndRefresh();
    });
  }

  Future<void> _onRecenter(AppLocalizations l10n) async {
    final messenger = ScaffoldMessenger.of(context);
    final status =
        await ref.read(discoveryControllerProvider.notifier).locateAndRefresh();
    if (!mounted) return;
    if (status == LocationStatus.serviceDisabled) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.homeLocationServiceOff)),
      );
    } else if (status == LocationStatus.denied ||
        status == LocationStatus.deniedForever) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.statePermissionDenied)),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openStation(String stationId) {
    if (widget.onOpenStation != null) {
      widget.onOpenStation!(stationId);
    } else {
      context.push('/stations/$stationId');
    }
  }

  Future<void> _navigateToStation(
    AppLocalizations l10n,
    MapStationPin? pin,
    double fallbackLat,
    double fallbackLng,
  ) async {
    final lat = pin?.latitude ?? fallbackLat;
    final lng = pin?.longitude ?? fallbackLng;
    final latStr = lat.toStringAsFixed(4);
    final lngStr = lng.toStringAsFixed(4);
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: 'geo:$latStr,$lngStr'));
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.stationDetailsNavigateCopied(latStr, lngStr)),
      ),
    );
  }

  void _openAddVehicle() {
    if (widget.onAddVehicle != null) {
      widget.onAddVehicle!();
    } else {
      context.push('/garage/add');
    }
  }

  void _showLocationSheet(BuildContext context, String? currentArea) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => SetLocationSheet(
        initialArea: currentArea,
        onApply: (area) =>
            ref.read(discoveryControllerProvider.notifier).setAreaLabel(area),
      ),
    );
  }

  void _showFilters(BuildContext context) {
    final view = ref.read(discoveryControllerProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => StationFiltersSheet(
        initialFilters: view.query.filters,
        availableConnectors: view.result.availableConnectors,
        availableOperators: view.result.availableOperators,
        onApply: (next) =>
            ref.read(discoveryControllerProvider.notifier).applyFilters(next),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.evColors;
    final session = ref.watch(sessionProvider);
    final view = ref.watch(discoveryControllerProvider);
    final mapAdapter = ref.watch(mapProviderAdapterProvider);
    final effectiveState = widget.debugStateOverride ?? view.dataState;
    final stations = view.result.stations;
    final hasVehicle = session.primaryVehicleLabel != null;
    final media = MediaQuery.of(context);
    final textScale = media.textScaler.scale(1.0);
    final topInset = media.padding.top;
    final bottomInset = media.padding.bottom;
    final navBarReserve = bottomInset + (textScale >= 1.5 ? 88.0 : 88.0);

    final canShowPins = effectiveState == ScreenDataState.success ||
        effectiveState == ScreenDataState.partial;

    final selectedStation = !canShowPins || _selectedStationId == null
        ? null
        : stations.where((s) => s.id == _selectedStationId).firstOrNull;
    final selectedPin = selectedStation == null
        ? null
        : view.result.pins
            .where((p) => p.id == selectedStation.id)
            .firstOrNull;

    final customMessage = switch (effectiveState) {
      ScreenDataState.error when view.result.notConfigured =>
        l10n.homeNoApiConfigured,
      ScreenDataState.empty when !view.result.isSampleData =>
        l10n.homeOsmEmptyNote,
      _ => null,
    };

    final locationLabel = view.query.areaLabel == 'Near you'
        ? l10n.homeNearYouLabel
        : (view.query.areaLabel ?? l10n.homeSetLocation);

    final floatingTopChrome = SafeArea(
      bottom: false,
      child: HomeTopControls(
        vehicleLabel: session.primaryVehicleLabel,
        vehicleIsUnverified: session.primaryVehicleIsUnverified,
        activeFilterCount: view.query.activeFilterCount,
        showSampleChip: view.result.isSampleData,
        searchController: _searchController,
        onVehicleTap: _openAddVehicle,
        onFilterTap: () => _showFilters(context),
        onSearchChanged: (v) {
          setState(() {});
          ref.read(discoveryControllerProvider.notifier).setSearchText(v);
        },
        onClearSearch: () {
          _searchController.clear();
          setState(() {});
          ref.read(discoveryControllerProvider.notifier).setSearchText('');
        },
      ),
    );

    final recenterButton = view.isLocating
        ? Container(
            width: V2Space.minTouchTarget,
            height: V2Space.minTouchTarget,
            decoration: BoxDecoration(
              color: c.card,
              shape: BoxShape.circle,
              boxShadow: V2Effects.floatingSurfaceShadow(),
            ),
            padding: const EdgeInsets.all(13),
            child: CircularProgressIndicator(strokeWidth: 2, color: c.accent),
          )
        : RoundIconButton(
            icon: Icons.my_location_rounded,
            backgroundColor: c.card,
            iconColor: c.accent,
            elevatedShadow: true,
            semanticLabel: l10n.galleryRecenterTooltip,
            onPressed: () => _onRecenter(l10n),
          );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: c.bg,
        extendBody: true,
        extendBodyBehindAppBar: true,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final h = constraints.maxHeight;
            final topReservePx = topInset + (textScale >= 1.5 ? 236.0 : 126.0);
            // Collapsed sheet always clears handle + title + Set location + floating nav.
            final sheetTitleReserve = textScale >= 1.5 ? 164.0 : 94.0;
            final collapsedPx = (navBarReserve + sheetTitleReserve)
                .clamp(176.0, h * 0.52);
            final minSize = (collapsedPx / h).clamp(0.18, 0.52);
            final initialSize = minSize;
            final midSize = 0.60.clamp(minSize, 0.88);
            final snapSizes = <double>{minSize, midSize, 0.90}.toList()..sort();

            final previewReservePx = selectedStation != null
                ? (navBarReserve + (textScale >= 1.5 ? 360.0 : 472.0))
                    .clamp(220.0, h * 0.72)
                : collapsedPx;

            final mapWidget = RepaintBoundary(
              child: mapAdapter.buildMap(
                centerLat: view.query.latitude,
                centerLng: view.query.longitude,
                showCompatibility: hasVehicle,
                selectedStationId: selectedStation?.id,
                topPaddingPx: topReservePx,
                bottomPaddingPx: previewReservePx,
                pins: canShowPins ? view.result.pins : const [],
                onStationSelected: (id) {
                  setState(() => _selectedStationId = id);
                },
                onMapTap: () {
                  if (_selectedStationId != null) {
                    setState(() => _selectedStationId = null);
                  }
                },
                onClusterTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.homeClusterZoomNotice),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
              ),
            );

            return Stack(
              fit: StackFit.expand,
              children: [
                // Full-bleed map edge-to-edge including behind the status bar
                Positioned.fill(child: mapWidget),

                // Floating search pill + filter button + vehicle chip
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: floatingTopChrome,
                ),

                // Collapsed "nearby chargers" sheet (hidden while a pin is selected)
                if (selectedStation == null) ...[
                  Positioned(
                    right: V2Space.screenMargin,
                    bottom: collapsedPx + V2Space.sm,
                    child: recenterButton,
                  ),
                  DraggableScrollableSheet(
                    key: const ValueKey('station-sheet'),
                    initialChildSize: initialSize,
                    minChildSize: minSize,
                    maxChildSize: 0.90,
                    snap: true,
                    snapSizes: snapSizes,
                    builder: (context, scrollController) {
                      return ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(V2Radii.sheet),
                        ),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: c.card,
                            boxShadow: V2Effects.floatingSurfaceShadow(),
                          ),
                          child: Stack(
                            children: [
                              _buildSheetContent(
                                context,
                                l10n,
                                c,
                                scrollController,
                                effectiveState,
                                stations,
                                hasVehicle,
                                locationLabel,
                                view.query.areaLabel,
                                customMessage,
                                navBarReserve,
                              ),
                              // Soft tonal fade so scrolling cards never peek sharply under the floating nav
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                height: navBarReserve + 18,
                                child: IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          c.card.withValues(alpha: 0.0),
                                          c.card,
                                          c.card,
                                        ],
                                        stops: const [0.0, 0.42, 1.0],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],

                // Marker-tap floating preview card bounded strictly between top chrome & bottom nav
                if (selectedStation != null)
                  Positioned(
                    left: V2Space.screenMargin,
                    right: V2Space.screenMargin,
                    top: topReservePx,
                    bottom: navBarReserve + V2Space.sm,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: SlideUpCard(
                        visible: true,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            recenterButton,
                            const SizedBox(height: V2Space.sm),
                            Flexible(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(V2Radii.card),
                                child: SingleChildScrollView(
                                  clipBehavior: Clip.hardEdge,
                                  child: StationPreviewCard(
                                    key: ValueKey(
                                      'preview-${selectedStation.id}',
                                    ),
                                    station: selectedStation,
                                    showCompatibility: hasVehicle,
                                    onNavigate: () => _navigateToStation(
                                      l10n,
                                      selectedPin,
                                      view.query.latitude,
                                      view.query.longitude,
                                    ),
                                    onViewDetails: () =>
                                        _openStation(selectedStation.id),
                                    onClose: () => setState(
                                      () => _selectedStationId = null,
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
              ],
            );
          },
        ),
        bottomNavigationBar: ExpandableNavBar(
          selectedIndex: 0,
          sessionOverride: session,
        ),
      ),
    );
  }

  Widget _buildSheetContent(
    BuildContext context,
    AppLocalizations l10n,
    EvSemanticColors c,
    ScrollController scrollController,
    ScreenDataState effectiveState,
    List<StationCardData> stations,
    bool hasVehicle,
    String locationLabel,
    String? currentArea,
    String? customMessage,
    double navBarReserve,
  ) {
    final showList = effectiveState == ScreenDataState.success ||
        effectiveState == ScreenDataState.partial;
    final headerCount = showList ? stations.length : 0;

    return ListView.builder(
      controller: scrollController,
      padding: EdgeInsets.fromLTRB(
        V2Space.screenMargin,
        10,
        V2Space.screenMargin,
        navBarReserve + V2Space.xl,
      ),
      itemCount: showList ? stations.length + 2 : 2,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: c.muted.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(V2Radii.pill),
                  ),
                ),
              ),
              Wrap(
                spacing: V2Space.sm,
                runSpacing: V2Space.xs,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n.homeSheetTitleCount(headerCount),
                    style: withTabularFigures(
                      Theme.of(context).textTheme.headlineSmall!,
                    ),
                  ),
                  InkWell(
                    onTap: () => _showLocationSheet(context, currentArea),
                    borderRadius: BorderRadius.circular(V2Radii.pill),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: V2Space.minTouchTarget,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 16,
                              color: c.muted,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                locationLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(color: c.muted),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: V2Space.gap),
            ],
          );
        }

        if (index == 1 && effectiveState != ScreenDataState.success) {
          return Padding(
            padding: const EdgeInsets.only(bottom: V2Space.gap),
            child: DataStateView(
              state: effectiveState,
              customMessage: customMessage,
              onRetry: () => ref
                  .read(discoveryControllerProvider.notifier)
                  .load(retrying: true),
              onSearchManually: () => _showLocationSheet(context, currentArea),
              onOpenSettings: widget.onOpenSettings,
            ),
          );
        }

        if (index == 1 && effectiveState == ScreenDataState.success) {
          return const SizedBox.shrink();
        }

        final station = stations[index - 2];
        return Padding(
          padding: const EdgeInsets.only(bottom: V2Space.gap),
          child: StationCard(
            key: ValueKey(station.id),
            station: station,
            showCompatibility: hasVehicle,
            onTap: () => _openStation(station.id),
          ),
        );
      },
    );
  }
}
