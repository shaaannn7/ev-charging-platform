import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @sampleDataBanner.
  ///
  /// In en, this message translates to:
  /// **'Sample data'**
  String get sampleDataBanner;

  /// No description provided for @sampleDataTag.
  ///
  /// In en, this message translates to:
  /// **'DEV_SEED_UNVERIFIED'**
  String get sampleDataTag;

  /// No description provided for @sampleDataTooltip.
  ///
  /// In en, this message translates to:
  /// **'Fictional preview data for development only.'**
  String get sampleDataTooltip;

  /// No description provided for @galleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Component Gallery'**
  String get galleryTitle;

  /// No description provided for @gallerySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Step 1: AMOLED tokens, status language, cards, markers, and state views'**
  String get gallerySubtitle;

  /// No description provided for @gallerySectionBadges.
  ///
  /// In en, this message translates to:
  /// **'Compatibility badges'**
  String get gallerySectionBadges;

  /// No description provided for @gallerySectionAvailability.
  ///
  /// In en, this message translates to:
  /// **'Availability & freshness pills'**
  String get gallerySectionAvailability;

  /// No description provided for @gallerySectionButtons.
  ///
  /// In en, this message translates to:
  /// **'Buttons (48 dp minimum)'**
  String get gallerySectionButtons;

  /// No description provided for @gallerySectionChips.
  ///
  /// In en, this message translates to:
  /// **'Chips & pills'**
  String get gallerySectionChips;

  /// No description provided for @gallerySectionMarkers.
  ///
  /// In en, this message translates to:
  /// **'Shape-coded map markers & clusters'**
  String get gallerySectionMarkers;

  /// No description provided for @gallerySectionCards.
  ///
  /// In en, this message translates to:
  /// **'Station cards'**
  String get gallerySectionCards;

  /// No description provided for @gallerySectionStates.
  ///
  /// In en, this message translates to:
  /// **'Data state views (9 states)'**
  String get gallerySectionStates;

  /// No description provided for @galleryStateSwitcherLabel.
  ///
  /// In en, this message translates to:
  /// **'Preview state'**
  String get galleryStateSwitcherLabel;

  /// No description provided for @statusFitsYourEv.
  ///
  /// In en, this message translates to:
  /// **'Fits your EV'**
  String get statusFitsYourEv;

  /// No description provided for @statusCheckConditions.
  ///
  /// In en, this message translates to:
  /// **'Check conditions'**
  String get statusCheckConditions;

  /// No description provided for @statusWontFit.
  ///
  /// In en, this message translates to:
  /// **'Won\'t fit'**
  String get statusWontFit;

  /// No description provided for @statusNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get statusNotVerified;

  /// No description provided for @availabilityAvailableNow.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get availabilityAvailableNow;

  /// No description provided for @availabilityUpdatedFormat.
  ///
  /// In en, this message translates to:
  /// **'{status} · updated {age}'**
  String availabilityUpdatedFormat(String status, String age);

  /// No description provided for @availabilityUpdateTimeUnknown.
  ///
  /// In en, this message translates to:
  /// **'{status} · update time unknown'**
  String availabilityUpdateTimeUnknown(String status);

  /// No description provided for @availabilityOccupied.
  ///
  /// In en, this message translates to:
  /// **'Occupied'**
  String get availabilityOccupied;

  /// No description provided for @availabilityOutOfOrder.
  ///
  /// In en, this message translates to:
  /// **'Out of order'**
  String get availabilityOutOfOrder;

  /// No description provided for @availabilityOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get availabilityOffline;

  /// No description provided for @availabilityUnknown.
  ///
  /// In en, this message translates to:
  /// **'Status unknown'**
  String get availabilityUnknown;

  /// No description provided for @availabilityStaleFormat.
  ///
  /// In en, this message translates to:
  /// **'Last reported {state}, {age}'**
  String availabilityStaleFormat(String state, String age);

  /// No description provided for @priceNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Price not available'**
  String get priceNotAvailable;

  /// No description provided for @feeNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get feeNotAvailable;

  /// No description provided for @pricePerKwhFormat.
  ///
  /// In en, this message translates to:
  /// **'₹{price}/kWh'**
  String pricePerKwhFormat(String price);

  /// No description provided for @maxPowerFormat.
  ///
  /// In en, this message translates to:
  /// **'Up to {kw} kW'**
  String maxPowerFormat(String kw);

  /// No description provided for @stationMaxPowerFormat.
  ///
  /// In en, this message translates to:
  /// **'Station max {kw} kW'**
  String stationMaxPowerFormat(String kw);

  /// No description provided for @connectorMaxPowerFormat.
  ///
  /// In en, this message translates to:
  /// **'Connector max {kw} kW'**
  String connectorMaxPowerFormat(String kw);

  /// No description provided for @distanceKmFormat.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String distanceKmFormat(String km);

  /// No description provided for @addEvToCheckFit.
  ///
  /// In en, this message translates to:
  /// **'Add your EV to check fit'**
  String get addEvToCheckFit;

  /// No description provided for @unverifiedSpecBadge.
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get unverifiedSpecBadge;

  /// No description provided for @fastChargingDc.
  ///
  /// In en, this message translates to:
  /// **'Fast charging (DC)'**
  String get fastChargingDc;

  /// No description provided for @standardChargingAc.
  ///
  /// In en, this message translates to:
  /// **'Standard charging (AC)'**
  String get standardChargingAc;

  /// No description provided for @actionNavigate.
  ///
  /// In en, this message translates to:
  /// **'Navigate'**
  String get actionNavigate;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get actionReport;

  /// No description provided for @actionFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get actionFilters;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// No description provided for @actionOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get actionOpenSettings;

  /// No description provided for @actionSearchManually.
  ///
  /// In en, this message translates to:
  /// **'Search manually'**
  String get actionSearchManually;

  /// No description provided for @stateLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading nearby chargers...'**
  String get stateLoading;

  /// No description provided for @stateSkeleton.
  ///
  /// In en, this message translates to:
  /// **'Preparing charger list...'**
  String get stateSkeleton;

  /// No description provided for @stateEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching chargers here. Try widening distance or clearing filters.'**
  String get stateEmpty;

  /// No description provided for @stateError.
  ///
  /// In en, this message translates to:
  /// **'Could not load chargers right now. Please try again.'**
  String get stateError;

  /// No description provided for @stateOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing last saved data — live status may be outdated.'**
  String get stateOffline;

  /// No description provided for @statePermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location is off. Search by area or city to find chargers.'**
  String get statePermissionDenied;

  /// No description provided for @stateRetrying.
  ///
  /// In en, this message translates to:
  /// **'Retrying connection...'**
  String get stateRetrying;

  /// No description provided for @stateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Showing updated charger status.'**
  String get stateSuccess;

  /// No description provided for @statePartial.
  ///
  /// In en, this message translates to:
  /// **'Some prices or connector details are unavailable from the source.'**
  String get statePartial;

  /// No description provided for @galleryRecenterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Recenter map on current location'**
  String get galleryRecenterTooltip;

  /// No description provided for @gallerySampleVehicleLabel.
  ///
  /// In en, this message translates to:
  /// **'Sample EV (4W)'**
  String get gallerySampleVehicleLabel;

  /// No description provided for @galleryStaleAgeSample.
  ///
  /// In en, this message translates to:
  /// **'3 h ago'**
  String get galleryStaleAgeSample;

  /// No description provided for @galleryLiveAgeSample.
  ///
  /// In en, this message translates to:
  /// **'2 min ago'**
  String get galleryLiveAgeSample;

  /// No description provided for @galleryMarkerCompatibleLabel.
  ///
  /// In en, this message translates to:
  /// **'Fits your EV, up to 50 kW'**
  String get galleryMarkerCompatibleLabel;

  /// No description provided for @galleryMarkerConditionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Check conditions, up to 7 kW'**
  String get galleryMarkerConditionalLabel;

  /// No description provided for @galleryMarkerIncompatibleLabel.
  ///
  /// In en, this message translates to:
  /// **'Won\'t fit your EV'**
  String get galleryMarkerIncompatibleLabel;

  /// No description provided for @galleryMarkerUnknownLabel.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get galleryMarkerUnknownLabel;

  /// No description provided for @galleryPreviewNoticeFormat.
  ///
  /// In en, this message translates to:
  /// **'Gallery preview: {action}'**
  String galleryPreviewNoticeFormat(String action);

  /// No description provided for @clusterMarkerSemanticFormat.
  ///
  /// In en, this message translates to:
  /// **'{count} chargers in this area'**
  String clusterMarkerSemanticFormat(int count);

  /// No description provided for @filterCountSemanticFormat.
  ///
  /// In en, this message translates to:
  /// **'{label}, {count} active'**
  String filterCountSemanticFormat(String label, int count);

  /// No description provided for @availabilityStateAvailable.
  ///
  /// In en, this message translates to:
  /// **'available'**
  String get availabilityStateAvailable;

  /// No description provided for @availabilityStateOccupied.
  ///
  /// In en, this message translates to:
  /// **'occupied'**
  String get availabilityStateOccupied;

  /// No description provided for @mapPlaceholderLabel.
  ///
  /// In en, this message translates to:
  /// **'Map preview unavailable'**
  String get mapPlaceholderLabel;

  /// No description provided for @mapPlaceholderDebugFormat.
  ///
  /// In en, this message translates to:
  /// **'Debug · {lat}, {lng} · Placeholder adapter'**
  String mapPlaceholderDebugFormat(String lat, String lng);

  /// No description provided for @mapPlaceholderSemantic.
  ///
  /// In en, this message translates to:
  /// **'Map preview showing {count} station markers'**
  String mapPlaceholderSemantic(int count);

  /// No description provided for @homeSetLocation.
  ///
  /// In en, this message translates to:
  /// **'Set location'**
  String get homeSetLocation;

  /// No description provided for @homeNearYouLabel.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get homeNearYouLabel;

  /// No description provided for @homeLocationServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on GPS to find chargers near you.'**
  String get homeLocationServiceOff;

  /// No description provided for @homeOsmEmptyNote.
  ///
  /// In en, this message translates to:
  /// **'No mapped chargers found within 25 km on OpenStreetMap. Try searching another area.'**
  String get homeOsmEmptyNote;

  /// No description provided for @homeSetLocationSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set location'**
  String get homeSetLocationSheetTitle;

  /// No description provided for @homeSetLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Enter area or city'**
  String get homeSetLocationHint;

  /// No description provided for @homeSetLocationClear.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get homeSetLocationClear;

  /// No description provided for @homeSetLocationApply.
  ///
  /// In en, this message translates to:
  /// **'Use area'**
  String get homeSetLocationApply;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get homeSearchHint;

  /// No description provided for @homeClearSearchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get homeClearSearchTooltip;

  /// No description provided for @homeToggleListTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch to list view'**
  String get homeToggleListTooltip;

  /// No description provided for @homeToggleMapTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch to map view'**
  String get homeToggleMapTooltip;

  /// No description provided for @homePreviewCloseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close station preview'**
  String get homePreviewCloseTooltip;

  /// No description provided for @homePreviewViewDetailsCta.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get homePreviewViewDetailsCta;

  /// No description provided for @navExpandTooltip.
  ///
  /// In en, this message translates to:
  /// **'Expand quick actions'**
  String get navExpandTooltip;

  /// No description provided for @navCollapseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Collapse quick actions'**
  String get navCollapseTooltip;

  /// No description provided for @navQuickActiveEvLabel.
  ///
  /// In en, this message translates to:
  /// **'Active EV'**
  String get navQuickActiveEvLabel;

  /// No description provided for @homeSheetTitleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} nearby chargers'**
  String homeSheetTitleCount(int count);

  /// No description provided for @homeClusterZoomNotice.
  ///
  /// In en, this message translates to:
  /// **'Cluster view preview — zoom and full clustering use the configured map provider.'**
  String get homeClusterZoomNotice;

  /// No description provided for @homeNavExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get homeNavExplore;

  /// No description provided for @homeNavGarage.
  ///
  /// In en, this message translates to:
  /// **'Garage'**
  String get homeNavGarage;

  /// No description provided for @homeNavSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get homeNavSaved;

  /// No description provided for @homeNavProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get homeNavProfile;

  /// No description provided for @homeNoApiConfigured.
  ///
  /// In en, this message translates to:
  /// **'Server URL is not configured yet. Connect an API endpoint to load live stations.'**
  String get homeNoApiConfigured;

  /// No description provided for @homeLocationChipSemantic.
  ///
  /// In en, this message translates to:
  /// **'Current area: {area}'**
  String homeLocationChipSemantic(String area);

  /// No description provided for @stationDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Station details'**
  String get stationDetailsTitle;

  /// No description provided for @stationDetailsPriceSection.
  ///
  /// In en, this message translates to:
  /// **'Price breakdown'**
  String get stationDetailsPriceSection;

  /// No description provided for @stationDetailsConnectorsSection.
  ///
  /// In en, this message translates to:
  /// **'Connectors'**
  String get stationDetailsConnectorsSection;

  /// No description provided for @stationDetailsHoursSection.
  ///
  /// In en, this message translates to:
  /// **'Hours & access'**
  String get stationDetailsHoursSection;

  /// No description provided for @stationDetailsSourceSection.
  ///
  /// In en, this message translates to:
  /// **'Source & reports'**
  String get stationDetailsSourceSection;

  /// No description provided for @stationDetailsNoReports.
  ///
  /// In en, this message translates to:
  /// **'No driver reports yet.'**
  String get stationDetailsNoReports;

  /// No description provided for @stationDetailsNavigateCopied.
  ///
  /// In en, this message translates to:
  /// **'Directions coordinates copied ({lat}, {lng}). Opening external maps uses a platform launcher in release.'**
  String stationDetailsNavigateCopied(String lat, String lng);

  /// No description provided for @stationDetailsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your list.'**
  String get stationDetailsSaved;

  /// No description provided for @stationDetailsUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Removed from saved list.'**
  String get stationDetailsUnsaved;

  /// No description provided for @stationDetailsSavedActive.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get stationDetailsSavedActive;

  /// No description provided for @stationDetailsLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Updated: {time}'**
  String stationDetailsLastSynced(String time);

  /// No description provided for @stationDetailsSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String stationDetailsSourceLabel(String source);

  /// No description provided for @stationDetailsHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get stationDetailsHoursLabel;

  /// No description provided for @stationDetailsAccessLabel.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get stationDetailsAccessLabel;

  /// No description provided for @stationDetailsParkingLabel.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get stationDetailsParkingLabel;

  /// No description provided for @stationDetailsVehicleUnverifiedNote.
  ///
  /// In en, this message translates to:
  /// **'Your selected EV spec is marked Unverified. Confirm connector fit before travelling.'**
  String get stationDetailsVehicleUnverifiedNote;

  /// No description provided for @stationDetailsAddVehiclePrompt.
  ///
  /// In en, this message translates to:
  /// **'Add your EV to check if these connectors fit.'**
  String get stationDetailsAddVehiclePrompt;

  /// No description provided for @stationDetailsAddVehicleCta.
  ///
  /// In en, this message translates to:
  /// **'Add EV'**
  String get stationDetailsAddVehicleCta;

  /// No description provided for @stationDetailsCompatibilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Compatibility'**
  String get stationDetailsCompatibilityTitle;

  /// No description provided for @stationDetailsNotFound.
  ///
  /// In en, this message translates to:
  /// **'Station details are unavailable right now.'**
  String get stationDetailsNotFound;

  /// No description provided for @addVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Add vehicle'**
  String get addVehicleTitle;

  /// No description provided for @addVehicleStepMake.
  ///
  /// In en, this message translates to:
  /// **'Make'**
  String get addVehicleStepMake;

  /// No description provided for @addVehicleStepModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get addVehicleStepModel;

  /// No description provided for @addVehicleStepVariant.
  ///
  /// In en, this message translates to:
  /// **'Variant'**
  String get addVehicleStepVariant;

  /// No description provided for @addVehicleStepConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get addVehicleStepConfirm;

  /// No description provided for @addVehicleSearchMakeHint.
  ///
  /// In en, this message translates to:
  /// **'Search make'**
  String get addVehicleSearchMakeHint;

  /// No description provided for @addVehicleSearchModelHint.
  ///
  /// In en, this message translates to:
  /// **'Search model'**
  String get addVehicleSearchModelHint;

  /// No description provided for @addVehicleSearchVariantHint.
  ///
  /// In en, this message translates to:
  /// **'Search variant'**
  String get addVehicleSearchVariantHint;

  /// No description provided for @addVehicleNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matching vehicles found. Try a shorter search.'**
  String get addVehicleNoMatches;

  /// No description provided for @addVehicleCategoryTwoWheeler.
  ///
  /// In en, this message translates to:
  /// **'2-wheeler'**
  String get addVehicleCategoryTwoWheeler;

  /// No description provided for @addVehicleCategoryThreeWheeler.
  ///
  /// In en, this message translates to:
  /// **'3-wheeler'**
  String get addVehicleCategoryThreeWheeler;

  /// No description provided for @addVehicleCategoryFourWheeler.
  ///
  /// In en, this message translates to:
  /// **'4-wheeler'**
  String get addVehicleCategoryFourWheeler;

  /// No description provided for @addVehicleVerificationLabel.
  ///
  /// In en, this message translates to:
  /// **'Spec status'**
  String get addVehicleVerificationLabel;

  /// No description provided for @addVehicleVerifiedBadge.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get addVehicleVerifiedBadge;

  /// No description provided for @addVehicleConnectorsLabel.
  ///
  /// In en, this message translates to:
  /// **'Supported connectors'**
  String get addVehicleConnectorsLabel;

  /// No description provided for @addVehicleMaxAcLabel.
  ///
  /// In en, this message translates to:
  /// **'Standard charging (AC)'**
  String get addVehicleMaxAcLabel;

  /// No description provided for @addVehicleMaxDcLabel.
  ///
  /// In en, this message translates to:
  /// **'Fast charging (DC)'**
  String get addVehicleMaxDcLabel;

  /// No description provided for @addVehicleNotListed.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get addVehicleNotListed;

  /// No description provided for @addVehicleConfirmCta.
  ///
  /// In en, this message translates to:
  /// **'Use this EV'**
  String get addVehicleConfirmCta;

  /// No description provided for @addVehicleSavedNotice.
  ///
  /// In en, this message translates to:
  /// **'Active EV updated: {name}'**
  String addVehicleSavedNotice(String name);

  /// No description provided for @addVehicleUnverifiedDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Vehicle specs shown here are marked Unverified. Check your owner\'s manual or charging port before relying on power ratings.'**
  String get addVehicleUnverifiedDisclaimer;

  /// No description provided for @addVehicleStepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}: {label}'**
  String addVehicleStepProgress(int current, int total, String label);

  /// No description provided for @devStateSwitcherTitle.
  ///
  /// In en, this message translates to:
  /// **'Dev state preview'**
  String get devStateSwitcherTitle;

  /// No description provided for @devStateSwitcherTooltip.
  ///
  /// In en, this message translates to:
  /// **'Open dev-only state switcher'**
  String get devStateSwitcherTooltip;

  /// No description provided for @devToggleVehicleLabel.
  ///
  /// In en, this message translates to:
  /// **'Simulate EV selected on Home'**
  String get devToggleVehicleLabel;

  /// No description provided for @devResetStateLabel.
  ///
  /// In en, this message translates to:
  /// **'Use repository state'**
  String get devResetStateLabel;

  /// No description provided for @filtersSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter chargers'**
  String get filtersSheetTitle;

  /// No description provided for @filtersGroupCompatibility.
  ///
  /// In en, this message translates to:
  /// **'Compatibility'**
  String get filtersGroupCompatibility;

  /// No description provided for @filtersGroupConnector.
  ///
  /// In en, this message translates to:
  /// **'Connector'**
  String get filtersGroupConnector;

  /// No description provided for @filtersGroupPowerMode.
  ///
  /// In en, this message translates to:
  /// **'Charging speed (AC / DC)'**
  String get filtersGroupPowerMode;

  /// No description provided for @filtersGroupMinPower.
  ///
  /// In en, this message translates to:
  /// **'Minimum power'**
  String get filtersGroupMinPower;

  /// No description provided for @filtersGroupAvailability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get filtersGroupAvailability;

  /// No description provided for @filtersGroupOperator.
  ///
  /// In en, this message translates to:
  /// **'Operator'**
  String get filtersGroupOperator;

  /// No description provided for @filtersGroupFreshness.
  ///
  /// In en, this message translates to:
  /// **'Data freshness'**
  String get filtersGroupFreshness;

  /// No description provided for @filtersAnyPower.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get filtersAnyPower;

  /// No description provided for @filtersMinPowerFormat.
  ///
  /// In en, this message translates to:
  /// **'{kw}+ kW'**
  String filtersMinPowerFormat(String kw);

  /// No description provided for @filtersNoConnectors.
  ///
  /// In en, this message translates to:
  /// **'No connector options available yet.'**
  String get filtersNoConnectors;

  /// No description provided for @filtersNoOperators.
  ///
  /// In en, this message translates to:
  /// **'No operator options available yet.'**
  String get filtersNoOperators;

  /// No description provided for @filtersClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get filtersClearAll;

  /// No description provided for @filtersApplyCount.
  ///
  /// In en, this message translates to:
  /// **'Apply ({count})'**
  String filtersApplyCount(int count);

  /// No description provided for @freshnessLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get freshnessLive;

  /// No description provided for @freshnessRecentlyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Recently updated'**
  String get freshnessRecentlyUpdated;

  /// No description provided for @freshnessOutdated.
  ///
  /// In en, this message translates to:
  /// **'Outdated'**
  String get freshnessOutdated;

  /// No description provided for @freshnessUserReported.
  ///
  /// In en, this message translates to:
  /// **'Driver reported'**
  String get freshnessUserReported;

  /// No description provided for @freshnessUnverified.
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get freshnessUnverified;

  /// No description provided for @searchScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Search chargers'**
  String get searchScreenTitle;

  /// No description provided for @searchRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecentTitle;

  /// No description provided for @searchClearRecent.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get searchClearRecent;

  /// No description provided for @searchResultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} matching chargers'**
  String searchResultsCount(int count);

  /// No description provided for @connectorSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Connector details'**
  String get connectorSheetTitle;

  /// No description provided for @connectorSheetSpeedLabel.
  ///
  /// In en, this message translates to:
  /// **'Speed type'**
  String get connectorSheetSpeedLabel;

  /// No description provided for @connectorSheetPowerLabel.
  ///
  /// In en, this message translates to:
  /// **'Maximum power'**
  String get connectorSheetPowerLabel;

  /// No description provided for @connectorSheetCompatibilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Compatibility'**
  String get connectorSheetCompatibilityLabel;

  /// No description provided for @connectorSheetAvailabilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Current status'**
  String get connectorSheetAvailabilityLabel;

  /// No description provided for @connectorSheetNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get connectorSheetNotesLabel;

  /// No description provided for @connectorSheetTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a connector for details'**
  String get connectorSheetTapHint;

  /// No description provided for @tariffSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Tariff breakdown'**
  String get tariffSheetTitle;

  /// No description provided for @tariffSheetViewAction.
  ///
  /// In en, this message translates to:
  /// **'View breakdown'**
  String get tariffSheetViewAction;

  /// No description provided for @tariffSheetDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Prices may change at the charger. Confirm the final rate on the station display before starting.'**
  String get tariffSheetDisclaimer;

  /// No description provided for @savedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved stations'**
  String get savedTitle;

  /// No description provided for @savedEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No saved stations yet. Save chargers from station details for quick access.'**
  String get savedEmptyMessage;

  /// No description provided for @savedBrowseCta.
  ///
  /// In en, this message translates to:
  /// **'Browse chargers'**
  String get savedBrowseCta;

  /// No description provided for @savedGuestSyncBanner.
  ///
  /// In en, this message translates to:
  /// **'Sign in to sync saved stations across devices. Stations saved now stay on this device for this session.'**
  String get savedGuestSyncBanner;

  /// No description provided for @savedSignInCta.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get savedSignInCta;

  /// No description provided for @savedRemoveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from saved'**
  String savedRemoveTooltip(String name);

  /// No description provided for @savedRemovedNotice.
  ///
  /// In en, this message translates to:
  /// **'Removed {name} from saved.'**
  String savedRemovedNotice(String name);

  /// No description provided for @savedUndoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get savedUndoAction;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Know if a charger fits before you go.'**
  String get splashTagline;

  /// No description provided for @splashContinueCta.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get splashContinueCta;

  /// No description provided for @welcomeSignInCta.
  ///
  /// In en, this message translates to:
  /// **'Sign in with mobile'**
  String get welcomeSignInCta;

  /// No description provided for @welcomeGuestCta.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get welcomeGuestCta;

  /// No description provided for @welcomeIntroCta.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get welcomeIntroCta;

  /// No description provided for @welcomeLanguageCta.
  ///
  /// In en, this message translates to:
  /// **'Language: English'**
  String get welcomeLanguageCta;

  /// No description provided for @introTitle1.
  ///
  /// In en, this message translates to:
  /// **'Check if a charger fits your EV'**
  String get introTitle1;

  /// No description provided for @introBody1.
  ///
  /// In en, this message translates to:
  /// **'See a clear badge — Fits your EV, Check conditions, Won\'t fit, or Not verified — before leaving home.'**
  String get introBody1;

  /// No description provided for @introTitle2.
  ///
  /// In en, this message translates to:
  /// **'Honest status & freshness'**
  String get introTitle2;

  /// No description provided for @introBody2.
  ///
  /// In en, this message translates to:
  /// **'Availability stays separate from compatibility. Stale or unknown chargers are never marked available.'**
  String get introBody2;

  /// No description provided for @introTitle3.
  ///
  /// In en, this message translates to:
  /// **'Plain prices, no hidden zero'**
  String get introTitle3;

  /// No description provided for @introBody3.
  ///
  /// In en, this message translates to:
  /// **'See ₹/kWh in clear tabular numbers. Missing prices always read \"Price not available\".'**
  String get introBody3;

  /// No description provided for @introSkipCta.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get introSkipCta;

  /// No description provided for @introNextCta.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get introNextCta;

  /// No description provided for @introDoneCta.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get introDoneCta;

  /// No description provided for @introStepIndicator.
  ///
  /// In en, this message translates to:
  /// **'Slide {current} of {total}'**
  String introStepIndicator(int current, int total);

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get languageTitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageEnglishNote.
  ///
  /// In en, this message translates to:
  /// **'Fully translated'**
  String get languageEnglishNote;

  /// No description provided for @languageOnlyTranslatedNote.
  ///
  /// In en, this message translates to:
  /// **'Only fully translated languages are offered here. Additional Indian languages will appear once translations are complete.'**
  String get languageOnlyTranslatedNote;

  /// No description provided for @locationTitle.
  ///
  /// In en, this message translates to:
  /// **'Find nearby chargers'**
  String get locationTitle;

  /// No description provided for @locationHeadline.
  ///
  /// In en, this message translates to:
  /// **'Foreground location only'**
  String get locationHeadline;

  /// No description provided for @locationBody.
  ///
  /// In en, this message translates to:
  /// **'Your location is used only while the app is open to rank nearby stations. Zero background tracking. You can search manually instead.'**
  String get locationBody;

  /// No description provided for @locationAllowCta.
  ///
  /// In en, this message translates to:
  /// **'Allow while using app'**
  String get locationAllowCta;

  /// No description provided for @locationManualCta.
  ///
  /// In en, this message translates to:
  /// **'Search manually instead'**
  String get locationManualCta;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number (+91)'**
  String get loginPhoneLabel;

  /// No description provided for @loginPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'98765 43210'**
  String get loginPhoneHint;

  /// No description provided for @loginPhoneError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit Indian mobile number.'**
  String get loginPhoneError;

  /// No description provided for @loginSendOtpCta.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get loginSendOtpCta;

  /// No description provided for @loginGuestLink.
  ///
  /// In en, this message translates to:
  /// **'Skip sign-in and continue as guest'**
  String get loginGuestLink;

  /// No description provided for @loginTermsNote.
  ///
  /// In en, this message translates to:
  /// **'Terms & Privacy: [TBD: REQUIRES HUMAN VERIFICATION]'**
  String get loginTermsNote;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify code'**
  String get otpTitle;

  /// No description provided for @otpSandboxBanner.
  ///
  /// In en, this message translates to:
  /// **'Sandbox OTP mode — no real SMS is sent. Use any 6-digit test code in dev preview.'**
  String get otpSandboxBanner;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code for {phone}'**
  String otpSentTo(String phone);

  /// No description provided for @otpCodeHint.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get otpCodeHint;

  /// No description provided for @otpInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter all 6 digits.'**
  String get otpInvalidError;

  /// No description provided for @otpVerifyCta.
  ///
  /// In en, this message translates to:
  /// **'Verify code'**
  String get otpVerifyCta;

  /// No description provided for @otpResendCta.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get otpResendCta;

  /// No description provided for @otpResentNotice.
  ///
  /// In en, this message translates to:
  /// **'New sandbox OTP requested.'**
  String get otpResentNotice;

  /// No description provided for @profileSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your profile'**
  String get profileSetupTitle;

  /// No description provided for @profileSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add a name if you\'d like — you can skip and start browsing right away.'**
  String get profileSetupSubtitle;

  /// No description provided for @profileSetupNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display name (optional)'**
  String get profileSetupNameLabel;

  /// No description provided for @profileSetupNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get profileSetupNameHint;

  /// No description provided for @profileSetupLegalNote.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you acknowledge draft terms and privacy policy: [TBD: REQUIRES HUMAN VERIFICATION].'**
  String get profileSetupLegalNote;

  /// No description provided for @profileSetupContinueCta.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get profileSetupContinueCta;

  /// No description provided for @garageTitle.
  ///
  /// In en, this message translates to:
  /// **'My garage'**
  String get garageTitle;

  /// No description provided for @garageAddCta.
  ///
  /// In en, this message translates to:
  /// **'Add EV'**
  String get garageAddCta;

  /// No description provided for @garageEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No vehicles added yet. Add your EV to check which chargers fit.'**
  String get garageEmptyMessage;

  /// No description provided for @garagePrimaryBadge.
  ///
  /// In en, this message translates to:
  /// **'Primary EV'**
  String get garagePrimaryBadge;

  /// No description provided for @garageSetPrimaryCta.
  ///
  /// In en, this message translates to:
  /// **'Set as primary'**
  String get garageSetPrimaryCta;

  /// No description provided for @garagePrimaryUpdated.
  ///
  /// In en, this message translates to:
  /// **'Primary EV updated: {name}'**
  String garagePrimaryUpdated(String name);

  /// No description provided for @garageGuestSyncBanner.
  ///
  /// In en, this message translates to:
  /// **'Sign in to sync your garage across devices. Vehicles added now stay available for this session.'**
  String get garageGuestSyncBanner;

  /// No description provided for @garageRemoveCta.
  ///
  /// In en, this message translates to:
  /// **'Remove vehicle'**
  String get garageRemoveCta;

  /// No description provided for @garageRemoveDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this vehicle?'**
  String get garageRemoveDialogTitle;

  /// No description provided for @garageRemoveDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This removes {name} from your garage list.'**
  String garageRemoveDialogBody(String name);

  /// No description provided for @garageCancelCta.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get garageCancelCta;

  /// No description provided for @garageConfirmRemoveCta.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get garageConfirmRemoveCta;

  /// No description provided for @garageRemovedNotice.
  ///
  /// In en, this message translates to:
  /// **'Removed {name} from garage.'**
  String garageRemovedNotice(String name);

  /// No description provided for @vehicleDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle details'**
  String get vehicleDetailTitle;

  /// No description provided for @vehicleDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'This vehicle is no longer in your garage.'**
  String get vehicleDetailNotFound;

  /// No description provided for @vehicleDetailBackCta.
  ///
  /// In en, this message translates to:
  /// **'Back to garage'**
  String get vehicleDetailBackCta;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get reportTitle;

  /// No description provided for @reportCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'What is wrong?'**
  String get reportCategoryLabel;

  /// No description provided for @reportCategoryNotWorking.
  ///
  /// In en, this message translates to:
  /// **'Not working'**
  String get reportCategoryNotWorking;

  /// No description provided for @reportCategoryWrongPrice.
  ///
  /// In en, this message translates to:
  /// **'Wrong price'**
  String get reportCategoryWrongPrice;

  /// No description provided for @reportCategoryWrongConnector.
  ///
  /// In en, this message translates to:
  /// **'Wrong connector'**
  String get reportCategoryWrongConnector;

  /// No description provided for @reportCategoryClosedOrBlocked.
  ///
  /// In en, this message translates to:
  /// **'Closed or blocked'**
  String get reportCategoryClosedOrBlocked;

  /// No description provided for @reportCategoryWrongLocation.
  ///
  /// In en, this message translates to:
  /// **'Wrong location'**
  String get reportCategoryWrongLocation;

  /// No description provided for @reportCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportCategoryOther;

  /// No description provided for @reportNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get reportNoteLabel;

  /// No description provided for @reportNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Describe what you saw at the station'**
  String get reportNoteHint;

  /// No description provided for @reportPhotoSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo evidence (optional)'**
  String get reportPhotoSectionTitle;

  /// No description provided for @reportPhotoPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Location metadata (EXIF/GPS) is stripped before storage.'**
  String get reportPhotoPrivacyNote;

  /// No description provided for @reportAddPhotoCta.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get reportAddPhotoCta;

  /// No description provided for @reportRemovePhotoCta.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get reportRemovePhotoCta;

  /// No description provided for @reportPhotoPlaceholderNotice.
  ///
  /// In en, this message translates to:
  /// **'Placeholder photo picker — attach native image_picker plugin once Flutter SDK is installed.'**
  String get reportPhotoPlaceholderNotice;

  /// No description provided for @reportSubmitCta.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get reportSubmitCta;

  /// No description provided for @reportSubmittingLabel.
  ///
  /// In en, this message translates to:
  /// **'Submitting report...'**
  String get reportSubmittingLabel;

  /// No description provided for @reportConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Report submitted'**
  String get reportConfirmationTitle;

  /// No description provided for @reportConfirmationBody.
  ///
  /// In en, this message translates to:
  /// **'Thank you for helping keep charging details accurate. Reports are reviewed before updating station info.'**
  String get reportConfirmationBody;

  /// No description provided for @reportConfirmationRef.
  ///
  /// In en, this message translates to:
  /// **'Reference: {id}'**
  String reportConfirmationRef(String id);

  /// No description provided for @reportViewHistoryCta.
  ///
  /// In en, this message translates to:
  /// **'View my reports'**
  String get reportViewHistoryCta;

  /// No description provided for @reportBackToStationCta.
  ///
  /// In en, this message translates to:
  /// **'Back to station'**
  String get reportBackToStationCta;

  /// No description provided for @reportHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'My reports'**
  String get reportHistoryTitle;

  /// No description provided for @reportHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have not submitted any station reports yet.'**
  String get reportHistoryEmpty;

  /// No description provided for @reportHistoryPhotoTag.
  ///
  /// In en, this message translates to:
  /// **'Photo attached'**
  String get reportHistoryPhotoTag;

  /// No description provided for @reportGuestBanner.
  ///
  /// In en, this message translates to:
  /// **'Sign in to track your submitted reports across devices.'**
  String get reportGuestBanner;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @accountGuestLabel.
  ///
  /// In en, this message translates to:
  /// **'Guest session'**
  String get accountGuestLabel;

  /// No description provided for @accountLocationNote.
  ///
  /// In en, this message translates to:
  /// **'Foreground location only · zero background tracking'**
  String get accountLocationNote;

  /// No description provided for @accountSectionPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences & privacy'**
  String get accountSectionPreferences;

  /// No description provided for @accountMenuReports.
  ///
  /// In en, this message translates to:
  /// **'My reports'**
  String get accountMenuReports;

  /// No description provided for @accountMenuPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy & location'**
  String get accountMenuPrivacy;

  /// No description provided for @accountMenuLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get accountMenuLanguage;

  /// No description provided for @accountMenuSupport.
  ///
  /// In en, this message translates to:
  /// **'Support tickets'**
  String get accountMenuSupport;

  /// No description provided for @accountMenuTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms & privacy notice'**
  String get accountMenuTerms;

  /// No description provided for @accountMenuDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountMenuDelete;

  /// No description provided for @accountMenuSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountMenuSignOut;

  /// No description provided for @accountSignOutDone.
  ///
  /// In en, this message translates to:
  /// **'Signed out to guest session.'**
  String get accountSignOutDone;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & location'**
  String get privacyTitle;

  /// No description provided for @privacyLocationToggleTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow location while using app'**
  String get privacyLocationToggleTitle;

  /// No description provided for @privacyLocationToggleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ranks nearby chargers only when open. Zero background tracking.'**
  String get privacyLocationToggleSubtitle;

  /// No description provided for @privacyExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get privacyExportTitle;

  /// No description provided for @privacyExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Request a copy of your account, garage, saved stations, and reports.'**
  String get privacyExportSubtitle;

  /// No description provided for @privacyExportCta.
  ///
  /// In en, this message translates to:
  /// **'Request data export'**
  String get privacyExportCta;

  /// No description provided for @privacyExportQueued.
  ///
  /// In en, this message translates to:
  /// **'Data export requested.'**
  String get privacyExportQueued;

  /// No description provided for @privacyExportSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to export your account data.'**
  String get privacyExportSignIn;

  /// No description provided for @termsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms & privacy'**
  String get termsTitle;

  /// No description provided for @termsTbdBadge.
  ///
  /// In en, this message translates to:
  /// **'[TBD: REQUIRES HUMAN VERIFICATION]'**
  String get termsTbdBadge;

  /// No description provided for @termsDraftBody.
  ///
  /// In en, this message translates to:
  /// **'Final Terms of Service and Privacy Policy have not yet been approved by legal counsel. No legal claims are invented in this build.'**
  String get termsDraftBody;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account permanently removes your profile, garage, saved stations, and personal identifiers. Confirm carefully.'**
  String get deleteAccountWarning;

  /// No description provided for @deleteAccountConfirmCheck.
  ///
  /// In en, this message translates to:
  /// **'I understand this action cannot be undone.'**
  String get deleteAccountConfirmCheck;

  /// No description provided for @deleteAccountCta.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccountCta;

  /// No description provided for @deleteAccountDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm account deletion'**
  String get deleteAccountDialogTitle;

  /// No description provided for @deleteAccountDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Proceed with deleting your account and signing out?'**
  String get deleteAccountDialogBody;

  /// No description provided for @deleteAccountDone.
  ///
  /// In en, this message translates to:
  /// **'Account deletion requested. Returned to guest session.'**
  String get deleteAccountDone;

  /// No description provided for @deleteAccountGuestNote.
  ///
  /// In en, this message translates to:
  /// **'Sign in first to manage or delete an account.'**
  String get deleteAccountGuestNote;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supportTitle;

  /// No description provided for @supportNewTicketTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a support ticket'**
  String get supportNewTicketTitle;

  /// No description provided for @supportSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get supportSubjectLabel;

  /// No description provided for @supportSubjectHint.
  ///
  /// In en, this message translates to:
  /// **'Brief summary'**
  String get supportSubjectHint;

  /// No description provided for @supportMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get supportMessageLabel;

  /// No description provided for @supportMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Share what happened and any station details'**
  String get supportMessageHint;

  /// No description provided for @supportValidationError.
  ///
  /// In en, this message translates to:
  /// **'Enter both a subject and a short message.'**
  String get supportValidationError;

  /// No description provided for @supportSubmitCta.
  ///
  /// In en, this message translates to:
  /// **'Submit ticket'**
  String get supportSubmitCta;

  /// No description provided for @supportSubmittedNotice.
  ///
  /// In en, this message translates to:
  /// **'Support ticket submitted.'**
  String get supportSubmittedNotice;

  /// No description provided for @supportHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Your tickets'**
  String get supportHistoryTitle;

  /// No description provided for @supportEmpty.
  ///
  /// In en, this message translates to:
  /// **'No support tickets yet.'**
  String get supportEmpty;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
