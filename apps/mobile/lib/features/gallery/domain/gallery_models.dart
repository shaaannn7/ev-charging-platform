import '../../../core/domain/charging_models.dart';

export '../../../core/domain/charging_models.dart';
export '../../../core/widgets/state_views.dart' show ScreenDataState;

/// Repository contract — screens read data ONLY through repository interfaces.
/// Fake implementations live strictly in lib/flavors/dev/ (never imported in release).
abstract class GalleryPreviewRepository {
  bool get isSampleData;
  List<StationCardData> getSampleStations();
}
