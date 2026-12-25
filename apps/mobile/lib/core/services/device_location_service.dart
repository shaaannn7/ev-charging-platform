import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

@immutable
class DeviceCoords {
  const DeviceCoords({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

enum LocationStatus {
  granted,
  serviceDisabled,
  denied,
  deniedForever,
  unavailable,
}

@immutable
class LocationFetchResult {
  const LocationFetchResult({
    required this.status,
    this.coords,
  });

  final LocationStatus status;
  final DeviceCoords? coords;

  bool get hasCoords => coords != null;
}

/// Foreground-only device location contract. Zero background tracking.
abstract class DeviceLocationService {
  Future<LocationFetchResult> getCurrentLocation({bool requestPermission = true});
  Stream<DeviceCoords> watchForegroundPosition();
}

/// Real hardware GPS implementation backed by `geolocator` (foreground only).
class GeolocatorLocationService implements DeviceLocationService {
  const GeolocatorLocationService();

  @override
  Future<LocationFetchResult> getCurrentLocation({
    bool requestPermission = true,
  }) async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        return const LocationFetchResult(status: LocationStatus.serviceDisabled);
      }

      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied && requestPermission) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever) {
        return const LocationFetchResult(status: LocationStatus.deniedForever);
      }
      if (perm == LocationPermission.denied) {
        return const LocationFetchResult(status: LocationStatus.denied);
      }

      // Try instant cached fused fix first when indoors, then refine with medium accuracy.
      final last = await Geolocator.getLastKnownPosition();
      try {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 6),
          ),
        );
        return LocationFetchResult(
          status: LocationStatus.granted,
          coords: DeviceCoords(latitude: pos.latitude, longitude: pos.longitude),
        );
      } on TimeoutException {
        if (last != null) {
          return LocationFetchResult(
            status: LocationStatus.granted,
            coords: DeviceCoords(latitude: last.latitude, longitude: last.longitude),
          );
        }
        return const LocationFetchResult(status: LocationStatus.unavailable);
      }
    } catch (_) {
      return const LocationFetchResult(status: LocationStatus.unavailable);
    }
  }

  @override
  Stream<DeviceCoords> watchForegroundPosition() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 30,
      ),
    ).map((p) => DeviceCoords(latitude: p.latitude, longitude: p.longitude));
  }
}

/// Safe no-op default used in widget/golden tests so tests stay deterministic offline.
class NoopDeviceLocationService implements DeviceLocationService {
  const NoopDeviceLocationService();

  @override
  Future<LocationFetchResult> getCurrentLocation({
    bool requestPermission = true,
  }) async {
    return const LocationFetchResult(status: LocationStatus.unavailable);
  }

  @override
  Stream<DeviceCoords> watchForegroundPosition() => const Stream.empty();
}

final deviceLocationServiceProvider = Provider<DeviceLocationService>(
  (_) => const NoopDeviceLocationService(),
);
