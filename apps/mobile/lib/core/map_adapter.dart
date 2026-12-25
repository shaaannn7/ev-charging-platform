import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'domain/charging_models.dart';
import 'theme/app_tokens.dart';
import 'widgets/station_marker.dart';

/// Swappable map adapter (SPEC.md §4 & UI_V2.md).
/// Vendor SDKs (MapLibre / OpenFreeMap, Google Maps, Mappls) plug in here
/// without rewriting screen widgets.
@immutable
class MapStationPin {
  const MapStationPin({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.verdict,
    required this.availability,
    this.availabilityFresh,
    this.distanceKm,
    this.maxPowerKw,
    this.clusterCount = 1,
    this.relativeX = 0.5,
    this.relativeY = 0.5,
  });

  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final CompatibilityVerdict verdict;
  final AvailabilityKind availability;

  /// True only when availability is AVAILABLE and freshness is LIVE.
  /// False downgrades compatible pins so stale/unknown stations are never green.
  final bool? availabilityFresh;
  final double? distanceKm;
  final double? maxPowerKw;
  final int clusterCount;

  /// Normalized placement hint (0..1) used only by the test/offline canvas.
  final double relativeX;
  final double relativeY;

  bool get isCluster => clusterCount > 1;
}

String? formatPinKw(double? maxPowerKw) {
  if (maxPowerKw == null) return null;
  final text = maxPowerKw % 1 == 0
      ? maxPowerKw.toStringAsFixed(0)
      : maxPowerKw.toStringAsFixed(1);
  return '$text kW';
}

abstract class MapProviderAdapter {
  String get providerKey;
  bool get isPlaceholder;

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
  });
}

/// Safe offline/test placeholder adapter (used only when no MapLibre provider is wired).
/// Coordinates & provider notes appear only when [showDebugOverlay] is true.
class SandboxMapAdapter implements MapProviderAdapter {
  const SandboxMapAdapter();

  @override
  String get providerKey => 'placeholder_canvas';

  @override
  bool get isPlaceholder => true;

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
    return _PlaceholderMapCanvas(
      centerLat: centerLat,
      centerLng: centerLng,
      pins: pins,
      onStationSelected: onStationSelected,
      selectedStationId: selectedStationId,
      showCompatibility: showCompatibility,
      showDebugOverlay: showDebugOverlay,
      topPaddingPx: topPaddingPx,
      bottomPaddingPx: bottomPaddingPx,
      onClusterTap: onClusterTap,
      onMapTap: onMapTap,
    );
  }
}

class _PlaceholderMapCanvas extends StatelessWidget {
  const _PlaceholderMapCanvas({
    required this.centerLat,
    required this.centerLng,
    required this.pins,
    required this.onStationSelected,
    required this.showCompatibility,
    required this.showDebugOverlay,
    required this.topPaddingPx,
    required this.bottomPaddingPx,
    this.selectedStationId,
    this.onClusterTap,
    this.onMapTap,
  });

  final double centerLat;
  final double centerLng;
  final List<MapStationPin> pins;
  final ValueChanged<String> onStationSelected;
  final String? selectedStationId;
  final bool showCompatibility;
  final bool showDebugOverlay;
  final double topPaddingPx;
  final double bottomPaddingPx;
  final VoidCallback? onClusterTap;
  final VoidCallback? onMapTap;

  @override
  Widget build(BuildContext context) {
    final c = context.evColors;
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;

    return Semantics(
      label: l10n.mapPlaceholderSemantic(pins.length),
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
                : (width * 0.50).clamp(136.0, 196.0);
            final topBound = math.max(16.0, topPaddingPx);
            final bottomReserve = math.max(bottomPaddingPx + 54.0, 120.0);
            final usableHeight = math.max(64.0, height - topBound - bottomReserve);

            return Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: onMapTap,
                  child: CustomPaint(
                    painter: _CalmRoadCanvasPainter(
                      roadColor: c.card,
                      minorColor: c.raised.withValues(alpha: 0.35),
                      accentColor: c.accent,
                    ),
                  ),
                ),
                if (!compactMap)
                  for (final pin in pins)
                    Positioned(
                      left: pin.isCluster
                          ? (pin.relativeX.clamp(0.14, 0.86) * width) - 24
                          : (pin.relativeX * width - (maxCalloutW + 36) / 2)
                              .clamp(
                              V2Space.sm,
                              math.max(
                                V2Space.sm,
                                width - (maxCalloutW + 36) - V2Space.sm,
                              ),
                            ),
                      top: (topBound + pin.relativeY * usableHeight).clamp(
                        topBound,
                        math.max(topBound, height - bottomReserve),
                      ),
                      child: pin.isCluster
                          ? StationClusterMarker(
                              count: pin.clusterCount,
                              dominantVerdict: pin.verdict,
                              showCompatibility: showCompatibility,
                              onTap:
                                  onClusterTap ?? () => onStationSelected(pin.id),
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
                              showCompatibility: showCompatibility,
                              isSelected: selectedStationId == pin.id,
                              maxWidth: maxCalloutW,
                              semanticLabel: _pinSemantic(l10n, pin),
                              onTap: () => onStationSelected(pin.id),
                            ),
                    ),
                Positioned(
                  left: V2Space.screenMargin,
                  right: 76.0,
                  top: bottomPaddingPx > 320 ? topPaddingPx - 2 : null,
                  bottom: bottomPaddingPx > 320
                      ? null
                      : math.max(V2Space.gap, bottomPaddingPx + V2Space.sm),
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
                          showDebugOverlay
                              ? l10n.mapPlaceholderDebugFormat(
                                  centerLat.toStringAsFixed(3),
                                  centerLng.toStringAsFixed(3),
                                )
                              : l10n.mapPlaceholderLabel,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tt.bodySmall?.copyWith(
                            fontSize: 11,
                            color: c.muted,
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
    if (showCompatibility) {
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

/// Calm dark charcoal road-network canvas used strictly by the offline/test adapter.
class _CalmRoadCanvasPainter extends CustomPainter {
  const _CalmRoadCanvasPainter({
    required this.roadColor,
    required this.minorColor,
    required this.accentColor,
  });

  final Color roadColor;
  final Color minorColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final minor = Paint()
      ..color = minorColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final arterial = Paint()
      ..color = roadColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.0
      ..strokeCap = StrokeCap.round;

    for (int i = 1; i <= 7; i++) {
      final y = h * (i / 8.0);
      canvas.drawLine(Offset(0, y + (i.isEven ? 10 : -8)), Offset(w, y - 6), minor);
    }
    for (int i = 1; i <= 4; i++) {
      final x = w * (i / 5.0);
      canvas.drawLine(Offset(x - 10, 0), Offset(x + 14, h), minor);
    }

    final highwayA = Path()
      ..moveTo(-10, h * 0.68)
      ..quadraticBezierTo(w * 0.36, h * 0.52, w * 0.52, h * 0.38)
      ..quadraticBezierTo(w * 0.72, h * 0.18, w + 10, h * 0.24);
    canvas.drawPath(highwayA, arterial);

    final highwayB = Path()
      ..moveTo(w * 0.16, -10)
      ..quadraticBezierTo(w * 0.42, h * 0.35, w * 0.56, h * 0.56)
      ..quadraticBezierTo(w * 0.68, h * 0.78, w * 0.90, h + 10);
    canvas.drawPath(highwayB, arterial);

    final center = Offset(w * 0.50, h * 0.46);
    canvas.drawCircle(
      center,
      20,
      Paint()..color = accentColor.withValues(alpha: 0.14),
    );
    canvas.drawCircle(
      center,
      20,
      Paint()
        ..color = accentColor.withValues(alpha: 0.32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
    canvas.drawCircle(center, 6, Paint()..color = accentColor);
  }

  @override
  bool shouldRepaint(covariant _CalmRoadCanvasPainter oldDelegate) =>
      oldDelegate.roadColor != roadColor ||
      oldDelegate.minorColor != minorColor ||
      oldDelegate.accentColor != accentColor;
}
