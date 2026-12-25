// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get sampleDataBanner => 'Sample data';

  @override
  String get sampleDataTag => 'DEV_SEED_UNVERIFIED';

  @override
  String get sampleDataTooltip =>
      'Fictional preview data for development only.';

  @override
  String get galleryTitle => 'Component Gallery';

  @override
  String get gallerySubtitle =>
      'Step 1: AMOLED tokens, status language, cards, markers, and state views';

  @override
  String get gallerySectionBadges => 'Compatibility badges';

  @override
  String get gallerySectionAvailability => 'Availability & freshness pills';

  @override
  String get gallerySectionButtons => 'Buttons (48 dp minimum)';

  @override
  String get gallerySectionChips => 'Chips & pills';

  @override
  String get gallerySectionMarkers => 'Shape-coded map markers & clusters';

  @override
  String get gallerySectionCards => 'Station cards';

  @override
  String get gallerySectionStates => 'Data state views (9 states)';

  @override
  String get galleryStateSwitcherLabel => 'Preview state';

  @override
  String get statusFitsYourEv => 'Fits your EV';

  @override
  String get statusCheckConditions => 'Check conditions';

  @override
  String get statusWontFit => 'Won\'t fit';

  @override
  String get statusNotVerified => 'Not verified';

  @override
  String get availabilityAvailableNow => 'Available';

  @override
  String availabilityUpdatedFormat(String status, String age) {
    return '$status · updated $age';
  }

  @override
  String availabilityUpdateTimeUnknown(String status) {
    return '$status · update time unknown';
  }

  @override
  String get availabilityOccupied => 'Occupied';

  @override
  String get availabilityOutOfOrder => 'Out of order';

  @override
  String get availabilityOffline => 'Offline';

  @override
  String get availabilityUnknown => 'Status unknown';

  @override
  String availabilityStaleFormat(String state, String age) {
    return 'Last reported $state, $age';
  }

  @override
  String get priceNotAvailable => 'Price not available';

  @override
  String get feeNotAvailable => 'Not available';

  @override
  String pricePerKwhFormat(String price) {
    return '₹$price/kWh';
  }

  @override
  String maxPowerFormat(String kw) {
    return 'Up to $kw kW';
  }

  @override
  String stationMaxPowerFormat(String kw) {
    return 'Station max $kw kW';
  }

  @override
  String connectorMaxPowerFormat(String kw) {
    return 'Connector max $kw kW';
  }

  @override
  String distanceKmFormat(String km) {
    return '$km km';
  }

  @override
  String get addEvToCheckFit => 'Add your EV to check fit';

  @override
  String get unverifiedSpecBadge => 'Unverified';

  @override
  String get fastChargingDc => 'Fast charging (DC)';

  @override
  String get standardChargingAc => 'Standard charging (AC)';

  @override
  String get actionNavigate => 'Navigate';

  @override
  String get actionSave => 'Save';

  @override
  String get actionReport => 'Report';

  @override
  String get actionFilters => 'Filters';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionOpenSettings => 'Open settings';

  @override
  String get actionSearchManually => 'Search manually';

  @override
  String get stateLoading => 'Loading nearby chargers...';

  @override
  String get stateSkeleton => 'Preparing charger list...';

  @override
  String get stateEmpty =>
      'No matching chargers here. Try widening distance or clearing filters.';

  @override
  String get stateError =>
      'Could not load chargers right now. Please try again.';

  @override
  String get stateOffline =>
      'You\'re offline. Showing last saved data — live status may be outdated.';

  @override
  String get statePermissionDenied =>
      'Location is off. Search by area or city to find chargers.';

  @override
  String get stateRetrying => 'Retrying connection...';

  @override
  String get stateSuccess => 'Showing updated charger status.';

  @override
  String get statePartial =>
      'Some prices or connector details are unavailable from the source.';

  @override
  String get galleryRecenterTooltip => 'Recenter map on current location';

  @override
  String get gallerySampleVehicleLabel => 'Sample EV (4W)';

  @override
  String get galleryStaleAgeSample => '3 h ago';

  @override
  String get galleryLiveAgeSample => '2 min ago';

  @override
  String get galleryMarkerCompatibleLabel => 'Fits your EV, up to 50 kW';

  @override
  String get galleryMarkerConditionalLabel => 'Check conditions, up to 7 kW';

  @override
  String get galleryMarkerIncompatibleLabel => 'Won\'t fit your EV';

  @override
  String get galleryMarkerUnknownLabel => 'Not verified';

  @override
  String galleryPreviewNoticeFormat(String action) {
    return 'Gallery preview: $action';
  }

  @override
  String clusterMarkerSemanticFormat(int count) {
    return '$count chargers in this area';
  }

  @override
  String filterCountSemanticFormat(String label, int count) {
    return '$label, $count active';
  }

  @override
  String get availabilityStateAvailable => 'available';

  @override
  String get availabilityStateOccupied => 'occupied';

  @override
  String get mapPlaceholderLabel => 'Map preview unavailable';

  @override
  String mapPlaceholderDebugFormat(String lat, String lng) {
    return 'Debug · $lat, $lng · Placeholder adapter';
  }

  @override
  String mapPlaceholderSemantic(int count) {
    return 'Map preview showing $count station markers';
  }

  @override
  String get homeSetLocation => 'Set location';

  @override
  String get homeNearYouLabel => 'Near you';

  @override
  String get homeLocationServiceOff => 'Turn on GPS to find chargers near you.';

  @override
  String get homeOsmEmptyNote =>
      'No mapped chargers found within 25 km on OpenStreetMap. Try searching another area.';

  @override
  String get homeSetLocationSheetTitle => 'Set location';

  @override
  String get homeSetLocationHint => 'Enter area or city';

  @override
  String get homeSetLocationClear => 'Reset';

  @override
  String get homeSetLocationApply => 'Use area';

  @override
  String get homeSearchHint => 'Search';

  @override
  String get homeClearSearchTooltip => 'Clear search';

  @override
  String get homeToggleListTooltip => 'Switch to list view';

  @override
  String get homeToggleMapTooltip => 'Switch to map view';

  @override
  String get homePreviewCloseTooltip => 'Close station preview';

  @override
  String get homePreviewViewDetailsCta => 'Details';

  @override
  String get navExpandTooltip => 'Expand quick actions';

  @override
  String get navCollapseTooltip => 'Collapse quick actions';

  @override
  String get navQuickActiveEvLabel => 'Active EV';

  @override
  String homeSheetTitleCount(int count) {
    return '$count nearby chargers';
  }

  @override
  String get homeClusterZoomNotice =>
      'Cluster view preview — zoom and full clustering use the configured map provider.';

  @override
  String get homeNavExplore => 'Explore';

  @override
  String get homeNavGarage => 'Garage';

  @override
  String get homeNavSaved => 'Saved';

  @override
  String get homeNavProfile => 'Profile';

  @override
  String get homeNoApiConfigured =>
      'Server URL is not configured yet. Connect an API endpoint to load live stations.';

  @override
  String homeLocationChipSemantic(String area) {
    return 'Current area: $area';
  }

  @override
  String get stationDetailsTitle => 'Station details';

  @override
  String get stationDetailsPriceSection => 'Price breakdown';

  @override
  String get stationDetailsConnectorsSection => 'Connectors';

  @override
  String get stationDetailsHoursSection => 'Hours & access';

  @override
  String get stationDetailsSourceSection => 'Source & reports';

  @override
  String get stationDetailsNoReports => 'No driver reports yet.';

  @override
  String stationDetailsNavigateCopied(String lat, String lng) {
    return 'Directions coordinates copied ($lat, $lng). Opening external maps uses a platform launcher in release.';
  }

  @override
  String get stationDetailsSaved => 'Saved to your list.';

  @override
  String get stationDetailsUnsaved => 'Removed from saved list.';

  @override
  String get stationDetailsSavedActive => 'Saved';

  @override
  String stationDetailsLastSynced(String time) {
    return 'Updated: $time';
  }

  @override
  String stationDetailsSourceLabel(String source) {
    return 'Source: $source';
  }

  @override
  String get stationDetailsHoursLabel => 'Hours';

  @override
  String get stationDetailsAccessLabel => 'Access';

  @override
  String get stationDetailsParkingLabel => 'Parking';

  @override
  String get stationDetailsVehicleUnverifiedNote =>
      'Your selected EV spec is marked Unverified. Confirm connector fit before travelling.';

  @override
  String get stationDetailsAddVehiclePrompt =>
      'Add your EV to check if these connectors fit.';

  @override
  String get stationDetailsAddVehicleCta => 'Add EV';

  @override
  String get stationDetailsCompatibilityTitle => 'Compatibility';

  @override
  String get stationDetailsNotFound =>
      'Station details are unavailable right now.';

  @override
  String get addVehicleTitle => 'Add vehicle';

  @override
  String get addVehicleStepMake => 'Make';

  @override
  String get addVehicleStepModel => 'Model';

  @override
  String get addVehicleStepVariant => 'Variant';

  @override
  String get addVehicleStepConfirm => 'Confirm';

  @override
  String get addVehicleSearchMakeHint => 'Search make';

  @override
  String get addVehicleSearchModelHint => 'Search model';

  @override
  String get addVehicleSearchVariantHint => 'Search variant';

  @override
  String get addVehicleNoMatches =>
      'No matching vehicles found. Try a shorter search.';

  @override
  String get addVehicleCategoryTwoWheeler => '2-wheeler';

  @override
  String get addVehicleCategoryThreeWheeler => '3-wheeler';

  @override
  String get addVehicleCategoryFourWheeler => '4-wheeler';

  @override
  String get addVehicleVerificationLabel => 'Spec status';

  @override
  String get addVehicleVerifiedBadge => 'Verified';

  @override
  String get addVehicleConnectorsLabel => 'Supported connectors';

  @override
  String get addVehicleMaxAcLabel => 'Standard charging (AC)';

  @override
  String get addVehicleMaxDcLabel => 'Fast charging (DC)';

  @override
  String get addVehicleNotListed => 'Not available';

  @override
  String get addVehicleConfirmCta => 'Use this EV';

  @override
  String addVehicleSavedNotice(String name) {
    return 'Active EV updated: $name';
  }

  @override
  String get addVehicleUnverifiedDisclaimer =>
      'Vehicle specs shown here are marked Unverified. Check your owner\'s manual or charging port before relying on power ratings.';

  @override
  String addVehicleStepProgress(int current, int total, String label) {
    return 'Step $current of $total: $label';
  }

  @override
  String get devStateSwitcherTitle => 'Dev state preview';

  @override
  String get devStateSwitcherTooltip => 'Open dev-only state switcher';

  @override
  String get devToggleVehicleLabel => 'Simulate EV selected on Home';

  @override
  String get devResetStateLabel => 'Use repository state';

  @override
  String get filtersSheetTitle => 'Filter chargers';

  @override
  String get filtersGroupCompatibility => 'Compatibility';

  @override
  String get filtersGroupConnector => 'Connector';

  @override
  String get filtersGroupPowerMode => 'Charging speed (AC / DC)';

  @override
  String get filtersGroupMinPower => 'Minimum power';

  @override
  String get filtersGroupAvailability => 'Availability';

  @override
  String get filtersGroupOperator => 'Operator';

  @override
  String get filtersGroupFreshness => 'Data freshness';

  @override
  String get filtersAnyPower => 'Any';

  @override
  String filtersMinPowerFormat(String kw) {
    return '$kw+ kW';
  }

  @override
  String get filtersNoConnectors => 'No connector options available yet.';

  @override
  String get filtersNoOperators => 'No operator options available yet.';

  @override
  String get filtersClearAll => 'Clear all';

  @override
  String filtersApplyCount(int count) {
    return 'Apply ($count)';
  }

  @override
  String get freshnessLive => 'Live';

  @override
  String get freshnessRecentlyUpdated => 'Recently updated';

  @override
  String get freshnessOutdated => 'Outdated';

  @override
  String get freshnessUserReported => 'Driver reported';

  @override
  String get freshnessUnverified => 'Unverified';

  @override
  String get searchScreenTitle => 'Search chargers';

  @override
  String get searchRecentTitle => 'Recent searches';

  @override
  String get searchClearRecent => 'Clear';

  @override
  String searchResultsCount(int count) {
    return '$count matching chargers';
  }

  @override
  String get connectorSheetTitle => 'Connector details';

  @override
  String get connectorSheetSpeedLabel => 'Speed type';

  @override
  String get connectorSheetPowerLabel => 'Maximum power';

  @override
  String get connectorSheetCompatibilityLabel => 'Compatibility';

  @override
  String get connectorSheetAvailabilityLabel => 'Current status';

  @override
  String get connectorSheetNotesLabel => 'Notes';

  @override
  String get connectorSheetTapHint => 'Tap a connector for details';

  @override
  String get tariffSheetTitle => 'Tariff breakdown';

  @override
  String get tariffSheetViewAction => 'View breakdown';

  @override
  String get tariffSheetDisclaimer =>
      'Prices may change at the charger. Confirm the final rate on the station display before starting.';

  @override
  String get savedTitle => 'Saved stations';

  @override
  String get savedEmptyMessage =>
      'No saved stations yet. Save chargers from station details for quick access.';

  @override
  String get savedBrowseCta => 'Browse chargers';

  @override
  String get savedGuestSyncBanner =>
      'Sign in to sync saved stations across devices. Stations saved now stay on this device for this session.';

  @override
  String get savedSignInCta => 'Sign in';

  @override
  String savedRemoveTooltip(String name) {
    return 'Remove $name from saved';
  }

  @override
  String savedRemovedNotice(String name) {
    return 'Removed $name from saved.';
  }

  @override
  String get savedUndoAction => 'Undo';

  @override
  String get splashTagline => 'Know if a charger fits before you go.';

  @override
  String get splashContinueCta => 'Continue';

  @override
  String get welcomeSignInCta => 'Sign in with mobile';

  @override
  String get welcomeGuestCta => 'Continue as guest';

  @override
  String get welcomeIntroCta => 'How it works';

  @override
  String get welcomeLanguageCta => 'Language: English';

  @override
  String get introTitle1 => 'Check if a charger fits your EV';

  @override
  String get introBody1 =>
      'See a clear badge — Fits your EV, Check conditions, Won\'t fit, or Not verified — before leaving home.';

  @override
  String get introTitle2 => 'Honest status & freshness';

  @override
  String get introBody2 =>
      'Availability stays separate from compatibility. Stale or unknown chargers are never marked available.';

  @override
  String get introTitle3 => 'Plain prices, no hidden zero';

  @override
  String get introBody3 =>
      'See ₹/kWh in clear tabular numbers. Missing prices always read \"Price not available\".';

  @override
  String get introSkipCta => 'Skip';

  @override
  String get introNextCta => 'Next';

  @override
  String get introDoneCta => 'Get started';

  @override
  String introStepIndicator(int current, int total) {
    return 'Slide $current of $total';
  }

  @override
  String get languageTitle => 'Choose language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageEnglishNote => 'Fully translated';

  @override
  String get languageOnlyTranslatedNote =>
      'Only fully translated languages are offered here. Additional Indian languages will appear once translations are complete.';

  @override
  String get locationTitle => 'Find nearby chargers';

  @override
  String get locationHeadline => 'Foreground location only';

  @override
  String get locationBody =>
      'Your location is used only while the app is open to rank nearby stations. Zero background tracking. You can search manually instead.';

  @override
  String get locationAllowCta => 'Allow while using app';

  @override
  String get locationManualCta => 'Search manually instead';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginPhoneLabel => 'Mobile number (+91)';

  @override
  String get loginPhoneHint => '98765 43210';

  @override
  String get loginPhoneError => 'Enter a valid 10-digit Indian mobile number.';

  @override
  String get loginSendOtpCta => 'Send OTP';

  @override
  String get loginGuestLink => 'Skip sign-in and continue as guest';

  @override
  String get loginTermsNote =>
      'Terms & Privacy: [TBD: REQUIRES HUMAN VERIFICATION]';

  @override
  String get otpTitle => 'Verify code';

  @override
  String get otpSandboxBanner =>
      'Sandbox OTP mode — no real SMS is sent. Use any 6-digit test code in dev preview.';

  @override
  String otpSentTo(String phone) {
    return 'Enter the 6-digit code for $phone';
  }

  @override
  String get otpCodeHint => '6-digit code';

  @override
  String get otpInvalidError => 'Enter all 6 digits.';

  @override
  String get otpVerifyCta => 'Verify code';

  @override
  String get otpResendCta => 'Resend code';

  @override
  String get otpResentNotice => 'New sandbox OTP requested.';

  @override
  String get profileSetupTitle => 'Set up your profile';

  @override
  String get profileSetupSubtitle =>
      'Add a name if you\'d like — you can skip and start browsing right away.';

  @override
  String get profileSetupNameLabel => 'Display name (optional)';

  @override
  String get profileSetupNameHint => 'Your name';

  @override
  String get profileSetupLegalNote =>
      'By continuing, you acknowledge draft terms and privacy policy: [TBD: REQUIRES HUMAN VERIFICATION].';

  @override
  String get profileSetupContinueCta => 'Continue';

  @override
  String get garageTitle => 'My garage';

  @override
  String get garageAddCta => 'Add EV';

  @override
  String get garageEmptyMessage =>
      'No vehicles added yet. Add your EV to check which chargers fit.';

  @override
  String get garagePrimaryBadge => 'Primary EV';

  @override
  String get garageSetPrimaryCta => 'Set as primary';

  @override
  String garagePrimaryUpdated(String name) {
    return 'Primary EV updated: $name';
  }

  @override
  String get garageGuestSyncBanner =>
      'Sign in to sync your garage across devices. Vehicles added now stay available for this session.';

  @override
  String get garageRemoveCta => 'Remove vehicle';

  @override
  String get garageRemoveDialogTitle => 'Remove this vehicle?';

  @override
  String garageRemoveDialogBody(String name) {
    return 'This removes $name from your garage list.';
  }

  @override
  String get garageCancelCta => 'Cancel';

  @override
  String get garageConfirmRemoveCta => 'Remove';

  @override
  String garageRemovedNotice(String name) {
    return 'Removed $name from garage.';
  }

  @override
  String get vehicleDetailTitle => 'Vehicle details';

  @override
  String get vehicleDetailNotFound =>
      'This vehicle is no longer in your garage.';

  @override
  String get vehicleDetailBackCta => 'Back to garage';

  @override
  String get reportTitle => 'Report an issue';

  @override
  String get reportCategoryLabel => 'What is wrong?';

  @override
  String get reportCategoryNotWorking => 'Not working';

  @override
  String get reportCategoryWrongPrice => 'Wrong price';

  @override
  String get reportCategoryWrongConnector => 'Wrong connector';

  @override
  String get reportCategoryClosedOrBlocked => 'Closed or blocked';

  @override
  String get reportCategoryWrongLocation => 'Wrong location';

  @override
  String get reportCategoryOther => 'Other';

  @override
  String get reportNoteLabel => 'Details (optional)';

  @override
  String get reportNoteHint => 'Describe what you saw at the station';

  @override
  String get reportPhotoSectionTitle => 'Photo evidence (optional)';

  @override
  String get reportPhotoPrivacyNote =>
      'Location metadata (EXIF/GPS) is stripped before storage.';

  @override
  String get reportAddPhotoCta => 'Add photo';

  @override
  String get reportRemovePhotoCta => 'Remove photo';

  @override
  String get reportPhotoPlaceholderNotice =>
      'Placeholder photo picker — attach native image_picker plugin once Flutter SDK is installed.';

  @override
  String get reportSubmitCta => 'Submit report';

  @override
  String get reportSubmittingLabel => 'Submitting report...';

  @override
  String get reportConfirmationTitle => 'Report submitted';

  @override
  String get reportConfirmationBody =>
      'Thank you for helping keep charging details accurate. Reports are reviewed before updating station info.';

  @override
  String reportConfirmationRef(String id) {
    return 'Reference: $id';
  }

  @override
  String get reportViewHistoryCta => 'View my reports';

  @override
  String get reportBackToStationCta => 'Back to station';

  @override
  String get reportHistoryTitle => 'My reports';

  @override
  String get reportHistoryEmpty =>
      'You have not submitted any station reports yet.';

  @override
  String get reportHistoryPhotoTag => 'Photo attached';

  @override
  String get reportGuestBanner =>
      'Sign in to track your submitted reports across devices.';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountGuestLabel => 'Guest session';

  @override
  String get accountLocationNote =>
      'Foreground location only · zero background tracking';

  @override
  String get accountSectionPreferences => 'Preferences & privacy';

  @override
  String get accountMenuReports => 'My reports';

  @override
  String get accountMenuPrivacy => 'Privacy & location';

  @override
  String get accountMenuLanguage => 'Language';

  @override
  String get accountMenuSupport => 'Support tickets';

  @override
  String get accountMenuTerms => 'Terms & privacy notice';

  @override
  String get accountMenuDelete => 'Delete account';

  @override
  String get accountMenuSignOut => 'Sign out';

  @override
  String get accountSignOutDone => 'Signed out to guest session.';

  @override
  String get privacyTitle => 'Privacy & location';

  @override
  String get privacyLocationToggleTitle => 'Allow location while using app';

  @override
  String get privacyLocationToggleSubtitle =>
      'Ranks nearby chargers only when open. Zero background tracking.';

  @override
  String get privacyExportTitle => 'Export my data';

  @override
  String get privacyExportSubtitle =>
      'Request a copy of your account, garage, saved stations, and reports.';

  @override
  String get privacyExportCta => 'Request data export';

  @override
  String get privacyExportQueued => 'Data export requested.';

  @override
  String get privacyExportSignIn => 'Sign in to export your account data.';

  @override
  String get termsTitle => 'Terms & privacy';

  @override
  String get termsTbdBadge => '[TBD: REQUIRES HUMAN VERIFICATION]';

  @override
  String get termsDraftBody =>
      'Final Terms of Service and Privacy Policy have not yet been approved by legal counsel. No legal claims are invented in this build.';

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String get deleteAccountWarning =>
      'Deleting your account permanently removes your profile, garage, saved stations, and personal identifiers. Confirm carefully.';

  @override
  String get deleteAccountConfirmCheck =>
      'I understand this action cannot be undone.';

  @override
  String get deleteAccountCta => 'Delete my account';

  @override
  String get deleteAccountDialogTitle => 'Confirm account deletion';

  @override
  String get deleteAccountDialogBody =>
      'Proceed with deleting your account and signing out?';

  @override
  String get deleteAccountDone =>
      'Account deletion requested. Returned to guest session.';

  @override
  String get deleteAccountGuestNote =>
      'Sign in first to manage or delete an account.';

  @override
  String get supportTitle => 'Support';

  @override
  String get supportNewTicketTitle => 'Create a support ticket';

  @override
  String get supportSubjectLabel => 'Subject';

  @override
  String get supportSubjectHint => 'Brief summary';

  @override
  String get supportMessageLabel => 'Message';

  @override
  String get supportMessageHint =>
      'Share what happened and any station details';

  @override
  String get supportValidationError =>
      'Enter both a subject and a short message.';

  @override
  String get supportSubmitCta => 'Submit ticket';

  @override
  String get supportSubmittedNotice => 'Support ticket submitted.';

  @override
  String get supportHistoryTitle => 'Your tickets';

  @override
  String get supportEmpty => 'No support tickets yet.';
}
