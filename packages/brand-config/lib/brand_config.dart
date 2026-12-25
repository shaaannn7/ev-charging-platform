/// Runtime brand configuration — single source of truth (SPEC.md §0 rule 4).
/// Never hardcode brand strings or final package IDs in apps or packages.
class BrandConfig {
  const BrandConfig({
    this.displayName = defaultDisplayName,
    this.shortName = defaultShortName,
    this.tagline = defaultTagline,
    this.androidApplicationId = defaultAndroidApplicationId,
    this.supportEmailPlaceholder = defaultSupportEmailPlaceholder,
    this.isBrandApproved = false,
  });

  static const String defaultDisplayName = '[BRAND_NAME]';
  static const String defaultShortName = '[BRAND_NAME]';
  static const String defaultTagline = 'Find chargers matched to your exact EV.';
  static const String defaultAndroidApplicationId =
      'com.example.evplatform.placeholder';
  static const String defaultSupportEmailPlaceholder = 'support@example.invalid';

  final String displayName;
  final String shortName;
  final String tagline;
  final String androidApplicationId;
  final String supportEmailPlaceholder;
  final bool isBrandApproved;
}
