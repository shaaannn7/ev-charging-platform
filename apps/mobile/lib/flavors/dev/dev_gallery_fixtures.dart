import '../../features/gallery/domain/gallery_models.dart';

/// DEV-FLAVOR ONLY fake repository.
/// Rules:
///   - Fictional station names ONLY (never real CPOs or real street addresses).
///   - Tagged DEV_SEED_UNVERIFIED.
///   - NEVER imported by release entry lib/main.dart!
class DevGalleryPreviewRepository implements GalleryPreviewRepository {
  const DevGalleryPreviewRepository();

  @override
  bool get isSampleData => true;

  @override
  List<StationCardData> getSampleStations() {
    return const [
      StationCardData(
        id: 'dev-sample-1',
        name: 'Amber Ridge Plaza Hub',
        distanceKm: 1.4,
        verdict: CompatibilityVerdict.compatible,
        maxPowerKw: 50,
        chargerSpeedLabel: 'Fast charging (DC)',
        availability: AvailabilityKind.available,
        freshness: FreshnessKind.live,
        lastReportedAgeLabel: '2 min ago',
        pricePerKwhInr: 18,
        sourceTag: 'DEV_SEED_UNVERIFIED',
      ),
      StationCardData(
        id: 'dev-sample-2',
        name: 'Banyan Square EV Point',
        distanceKm: 2.8,
        verdict: CompatibilityVerdict.conditional,
        maxPowerKw: 7.2,
        chargerSpeedLabel: 'Standard charging (AC)',
        availability: AvailabilityKind.available,
        freshness: FreshnessKind.outdated,
        lastReportedAgeLabel: '3 h ago',
        pricePerKwhInr: 14.5,
        sourceTag: 'DEV_SEED_UNVERIFIED',
      ),
      StationCardData(
        id: 'dev-sample-3',
        name: 'Kaveri Tech Park Bay',
        distanceKm: 4.1,
        verdict: CompatibilityVerdict.incompatible,
        chargerSpeedLabel: 'Fast charging (DC)',
        availability: AvailabilityKind.outOfOrder,
        freshness: FreshnessKind.live,
        lastReportedAgeLabel: '5 min ago',
        pricePerKwhInr: null, // Must render "Price not available", never ₹0 or blank
        sourceTag: 'DEV_SEED_UNVERIFIED',
      ),
      StationCardData(
        id: 'dev-sample-4',
        name: 'Solstice Mall Parking',
        distanceKm: 5.6,
        verdict: CompatibilityVerdict.unknown,
        availability: AvailabilityKind.unknown,
        freshness: FreshnessKind.unverified,
        pricePerKwhInr: null,
        sourceTag: 'DEV_SEED_UNVERIFIED',
      ),
    ];
  }
}
