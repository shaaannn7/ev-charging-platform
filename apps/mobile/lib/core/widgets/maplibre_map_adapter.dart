import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../l10n/app_localizations.dart';
import '../domain/charging_models.dart';
import '../map_adapter.dart';
import '../theme/app_tokens.dart';
import 'station_marker.dart';

/// Free, no-API-key dark vector street map style hosted by OpenFreeMap.
/// Attribution required by UI_V2.md is always kept visible on the map.
const kOpenFreeMapDarkStyleUrl = 'https://tiles.openfreemap.org/styles/dark';
const kOpenFreeMapAttribution = 'OpenFreeMap © OpenMapTiles Data from OpenStreetMap';

/// Real interactive MapLibre GL vector map adapter behind [MapProviderAdapter].
/// Renders full-bleed dark vector streets + overlaid accessible Flutter callout
/// pills (`name`, `distance`, `kW`) synchronized via `toScreenLocationBatch`.
class MapLibreMapAdapter implements MapProviderAdapter {
  const MapLibreMapAdapter({
    this.styleUrl = kOpenFreeMapDarkStyleUrl,
    this.attributionText = kOpenFreeMapAttribution,
  });

  final String styleUrl;
  final String attributionText;

  @override
  String get providerKey => 'maplibre_openfreemap';

  @override
  bool get isPlaceholder => false;

  @override
  Widget buildMap({
    required double centerLat,
    required double centerLng,
    required List<MapStationPin> pins,
    required ValueChanged<String> onStationSelected,
    String? selectedStationId,
    bool showCompatibility = true,
    bool showDebugOverlay = false,
    double topPaddingPx = 0,
    double bottomPaddingPx = 0,
    VoidCallback? onClusterTap,
    VoidCallback? onMapTap,
  }) {
    return _InteractiveMapLibreView(
      styleUrl: styleUrl,
      attributionText: attributionText,
      centerLat: centerLat,
      centerLng: centerLng,
      pins: pins,
      selectedStationId: selectedStationId,
      showCompatibility: showCompatibility,
      showDebugOverlay: showDebugOverlay,
      topPaddingPx: topPaddingPx,
      bottomPaddingPx: bottomPaddingPx,
      onStationSelected: onStationSelected,
      onClusterTap: onClusterTap,
      onMapTap: onMapTap,
    );
  }
}

class _InteractiveMapLibreView extends StatefulWidget {
  const _InteractiveMapLibreView({
    required this.styleUrl,
    required this.attributionText,
    required this.centerLat,
    required this.centerLng,
    required this.pins,
    required this.showCompatibility,
    required this.showDebugOverlay,
    required this.topPaddingPx,
    required this.bottomPaddingPx,
    required this.onStationSelected,
    this.selectedStationId,
    this.onClusterTap,
    this.onMapTap,
  });

  final String styleUrl;
  final String attributionText;
  final double centerLat;
  final double centerLng;
  final List<MapStationPin> pins;
  final String? selectedStationId;
  final bool showCompatibility;
  final bool showDebugOverlay;
  final double topPaddingPx;
  final double bottomPaddingPx;
  final ValueChanged<String> onStationSelected;
  final VoidCallback? onClusterTap;
  final VoidCallback? onMapTap;

  @override
  State<_InteractiveMapLibreView> createState() =>
      _InteractiveMapLibreViewState();
}

class _InteractiveMapLibreViewState extends State<_InteractiveMapLibreView> {
  MapLibreMapController? _controller;
  bool _styleReady = false;
  bool _projecting = false;
  bool _needsReproject = false;

  Offset? _centerPoint;
  Map<String, Offset> _pinPoints = const {};

  @override
  void didUpdateWidget(covariant _InteractiveMapLibreView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final centerMoved = (oldWidget.centerLat - widget.centerLat).abs() > 0.0005 ||
        (oldWidget.centerLng - widget.centerLng).abs() > 0.0005;
    if (centerMoved && _controller != null && _styleReady) {
      _controller!.animateCamera(
        CameraUpdate.newLatLng(LatLng(widget.centerLat, widget.centerLng)),
      );
    }
    if (((oldWidget.bottomPaddingPx - widget.bottomPaddingPx).abs() > 4 ||
            (oldWidget.topPaddingPx - widget.topPaddingPx).abs() > 4) &&
        _controller != null &&
        _styleReady) {
      _applyContentInsets();
    }
    if (oldWidget.pins != widget.pins || centerMoved) {
      _scheduleProject();
    }
    if (oldWidget.selectedStationId != widget.selectedStationId &&
        widget.selectedStationId != null &&
        _controller != null &&
        _styleReady) {
      final target = widget.pins
          .where((p) => p.id == widget.selectedStationId)
          .firstOrNull;
      if (target != null) {
        _controller!.animateCamera(
          CameraUpdate.newLatLng(LatLng(target.latitude, target.longitude)),
        );
      }
    }
  }

  Future<void> _applyContentInsets() async {
    final ctrl = _controller;
    if (ctrl == null || !_styleReady) return;
    try {
      await ctrl.updateContentInsets(
        EdgeInsets.only(
          top: widget.topPaddingPx,
          bottom: widget.bottomPaddingPx,
        ),
        false,
      );
    } catch (_) {
      // Safe no-op if platform view is tearing down.
    }
  }

  void _scheduleProject() {
    if (!_styleReady || _controller == null) return;
    if (_projecting) {
      _needsReproject = true;
      return;
    }
    _projectAll();
  }

  Future<void> _projectAll() async {
    final controller = _controller;
    if (controller == null || !_styleReady) return;
    _projecting = true;
    try {
      final coords = <LatLng>[
        LatLng(widget.centerLat, widget.centerLng),
        for (final p in widget.pins) LatLng(p.latitude, p.longitude),
      ];
      final points = await controller.toScreenLocationBatch(coords);
      if (!mounted) return;
      final nextPins = <String, Offset>{};
      for (int i = 0; i < widget.pins.length && i + 1 < points.length; i++) {
        final pt = points[i + 1];
        nextPins[widget.pins[i].id] = Offset(pt.x.toDouble(), pt.y.toDouble());
      }
      setState(() {
        if (points.isNotEmpty) {
          _centerPoint = Offset(points.first.x.toDouble(), points.first.y.toDouble());
        }
        _pinPoints = nextPins;
      });
    } catch (_) {
      // Ignore transient projection failures while platform surface initializes.
    } finally {
      _projecting = false;
      if (_needsReproject && mounted) {
        _needsReproject = false;
        _projectAll();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;

    return Semantics(
      label: l10n.mapPlaceholderSemantic(widget.pins.length),
      child: ColoredBox(
        color: c.bg,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final compactMap = height < 190;
            final textScale = MediaQuery.textScalerOf(context).scale(1.0);
            final maxCalloutW = textScale >= 1.5
                ? (width * 0.48).clamp(124.0, 160.0)
                : (width * 0.50).clamp(140.0, 196.0);
            final attrRightInset = 68.0; // leave room for recenter button

            return Stack(
              fit: StackFit.expand,
              children: [
                MapLibreMap(
                  styleString: widget.styleUrl,
                  initialCameraPosition: CameraPosition(
                    target: LatLng(widget.centerLat, widget.centerLng),
                    zoom: 13.0,
                  ),
                  trackCameraPosition: true,
                  compassEnabled: false,
                  rotateGesturesEnabled: false,
                  tiltGesturesEnabled: false,
                  logoEnabled: false,
                  attributionEnabled: false,
                  minMaxZoomPreference: const MinMaxZoomPreference(4.0, 18.0),
                  onMapCreated: (ctrl) {
                    _controller = ctrl;
                  },
                  onStyleLoadedCallback: () async {
                    if (!mounted) return;
                    setState(() => _styleReady = true);
                    await _applyContentInsets();
                    _controller?.moveCamera(
                      CameraUpdate.newLatLng(
                        LatLng(widget.centerLat, widget.centerLng),
                      ),
                    );
                    _scheduleProject();
                  },
                  onCameraMove: (_) => _scheduleProject(),
                  onCameraIdle: _scheduleProject,
                  onMapClick: (_, __) => widget.onMapTap?.call(),
                ),
                // Center user/search beacon
                if (_centerPoint != null &&
                    _centerPoint!.dx > -24 &&
                    _centerPoint!.dx < width + 24 &&
                    _centerPoint!.dy > -24 &&
                    _centerPoint!.dy < height + 24)
                  Positioned(
                    left: _centerPoint!.dx - 18,
                    top: _centerPoint!.dy - 18,
                    child: IgnorePointer(
                      child: _CenterBeacon(color: c.accent),
                    ),
                  ),
                // Overlaid accessible callout pills synced to real lat/lng
                if (!compactMap && _styleReady)
                  for (final pin in widget.pins)
                    if (_pinPoints[pin.id] case final pos?)
                      if (pos.dx > -maxCalloutW &&
                          pos.dx < width + maxCalloutW &&
                          pos.dy > -64 &&
                          pos.dy < height + 64)
                        Positioned(
                          left: pin.isCluster
                              ? (pos.dx - 24).clamp(
                                  V2Space.xs,
                                  math.max(V2Space.xs, width - 52),
                                )
                              : (pos.dx - 16).clamp(
                                  V2Space.xs,
                                  math.max(
                                    V2Space.xs,
                                    width - maxCalloutW - 44,
                                  ),
                                ),
                          top: (pos.dy - 24).clamp(
                            math.max(V2Space.xs, widget.topPaddingPx * 0.85),
                            math.max(
                              V2Space.xs,
                              height - widget.bottomPaddingPx - 56,
                            ),
                          ),
                          child: pin.isCluster
                              ? StationClusterMarker(
                                  count: pin.clusterCount,
                                  dominantVerdict: pin.verdict,
                                  showCompatibility: widget.showCompatibility,
                                  onTap: widget.onClusterTap ??
                                      () => widget.onStationSelected(pin.id),
                                )
                              : StationMapMarker(
                                  verdict: pin.verdict,
                                  availabilityFresh: pin.availabilityFresh,
                                  name: pin.name,
                                  distanceLabel: pin.distanceKm != null
                                      ? l10n.distanceKmFormat(
                                          pin.distanceKm!.toStringAsFixed(1),
                                        )
                                      : null,
                                  powerLabel: formatPinKw(pin.maxPowerKw),
                                  showCompatibility: widget.showCompatibility,
                                  isSelected: widget.selectedStationId == pin.id,
                                  maxWidth: maxCalloutW,
                                  semanticLabel: _pinSemantic(l10n, pin),
                                  onTap: () => widget.onStationSelected(pin.id),
                                ),
                        ),
                // Required visible attribution: above collapsed sheet, or top-left below floating chrome when preview card is open
                Positioned(
                  left: V2Space.screenMargin,
                  right: attrRightInset,
                  top: widget.selectedStationId != null
                      ? math.max(V2Space.sm, widget.topPaddingPx - 2)
                      : null,
                  bottom: widget.selectedStationId != null
                      ? null
                      : math.max(V2Space.gap, widget.bottomPaddingPx + 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: IgnorePointer(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: c.card.withValues(alpha: 0.90),
                          borderRadius: BorderRadius.circular(V2Radii.pill),
                        ),
                        child: Text(
                          widget.showDebugOverlay
                              ? '${widget.attributionText} · ${widget.centerLat.toStringAsFixed(3)}, ${widget.centerLng.toStringAsFixed(3)}'
                              : widget.attributionText,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tt.bodySmall?.copyWith(
                            fontSize: 10,
                            color: c.muted,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _pinSemantic(AppLocalizations l10n, MapStationPin pin) {
    final parts = <String>[pin.name];
    if (pin.distanceKm != null) {
      parts.add(l10n.distanceKmFormat(pin.distanceKm!.toStringAsFixed(1)));
    }
    if (widget.showCompatibility) {
      parts.add(_verdictText(l10n, pin.verdict));
    } else if (pin.maxPowerKw != null) {
      parts.add(l10n.stationMaxPowerFormat(pin.maxPowerKw!.toStringAsFixed(0)));
    }
    return parts.join(', ');
  }

  String _verdictText(AppLocalizations l10n, CompatibilityVerdict verdict) {
    return switch (verdict) {
      CompatibilityVerdict.compatible => l10n.statusFitsYourEv,
      CompatibilityVerdict.conditional => l10n.statusCheckConditions,
      CompatibilityVerdict.incompatible => l10n.statusWontFit,
      CompatibilityVerdict.unknown => l10n.statusNotVerified,
    };
  }
}

class _CenterBeacon extends StatelessWidget {
  const _CenterBeacon({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 36,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.16),
              border: Border.all(
                color: color.withValues(alpha: 0.35),
                width: 1,
              ),
            ),
          ),
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              border: Border.all(color: context.evColors.bg, width: 2),
            ),
          ),
        ],
      ),
    );
  }
}
