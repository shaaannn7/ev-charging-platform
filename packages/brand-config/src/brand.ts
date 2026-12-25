/**
 * Runtime brand configuration — single source of truth (SPEC.md §0 rule 4).
 * Never hardcode brand strings or final package IDs in apps or packages.
 */
export interface BrandConfig {
  readonly displayName: string;
  readonly shortName: string;
  readonly tagline: string;
  readonly androidApplicationId: string;
  readonly supportEmailPlaceholder: string;
  readonly isBrandApproved: boolean;
}

export const DEFAULT_BRAND_CONFIG: BrandConfig = {
  displayName: '[BRAND_NAME]',
  shortName: '[BRAND_NAME]',
  tagline: 'Find chargers matched to your exact EV.',
  androidApplicationId: 'com.example.evplatform.placeholder',
  supportEmailPlaceholder: 'support@example.invalid',
  isBrandApproved: false,
};

export function resolveBrandConfig(
  overrides?: Partial<Pick<BrandConfig, 'displayName' | 'shortName' | 'androidApplicationId' | 'isBrandApproved'>>,
): BrandConfig {
  return {
    ...DEFAULT_BRAND_CONFIG,
    ...(overrides?.displayName ? { displayName: overrides.displayName } : {}),
    ...(overrides?.shortName ? { shortName: overrides.shortName } : {}),
    ...(overrides?.androidApplicationId ? { androidApplicationId: overrides.androidApplicationId } : {}),
    ...(overrides?.isBrandApproved !== undefined ? { isBrandApproved: overrides.isBrandApproved } : {}),
  };
}
