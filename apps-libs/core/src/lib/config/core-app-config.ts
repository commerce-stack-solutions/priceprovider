import { InjectionToken, Provider } from '@angular/core';

/**
 * App-specific configuration of the shared core/corebusiness libraries
 * (Job #11, Samuel's interview decision: make the core library
 * app-agnostic). Every consuming app supplies its own values via
 * {@link provideCoreAppConfig} in its app.config - brand, permission
 * prefix, API base URL and OIDC client are no longer hard-coded in the
 * library. The defaults below keep the historical pricemanager values,
 * so an app that provides nothing behaves exactly as before.
 */
export interface CoreOidcConfig {
  /** Keycloak issuer URI, e.g. http://localhost:8081/realms/priceprovider */
  issuerUri: string;
  /** OIDC client id of this app (own client in the shared realm). */
  clientId: string;
  scope: string;
  requireHttps: boolean;
  /**
   * Alternate client id whose resource_access roles are accepted as a
   * fallback when the app client carries no roles (legacy deployments).
   */
  altClientId?: string;
}

export interface CoreAppConfig {
  /** Header brand text, e.g. 'price|manager' or 'Product | Manager'. */
  brand: string;
  /**
   * Permission namespace without trailing colon, e.g.
   * 'priceprovider.admin' or 'productdataprovider.admin'. Permissions
   * follow `<permissionPrefix>:<DataType>:<read|write|delete>`.
   */
  permissionPrefix: string;
  /**
   * Base URL prepended to `admin/api/...` calls. Must end with '/';
   * '/' makes the library call the app's own origin (dev proxy /
   * same-origin deployment) instead of an absolute backend URL.
   */
  apiBaseUrl: string;
  oidc: CoreOidcConfig;
}

export const DEFAULT_CORE_APP_CONFIG: CoreAppConfig = {
  brand: 'price|manager',
  permissionPrefix: 'priceprovider.admin',
  apiBaseUrl: 'http://localhost:8080/',
  oidc: {
    issuerUri: 'http://localhost:8081/realms/priceprovider',
    clientId: 'priceprovider-app',
    scope: 'openid profile email',
    requireHttps: false,
    altClientId: 'priceproviderservice',
  },
};

export const CORE_APP_CONFIG = new InjectionToken<CoreAppConfig>(
  'CORE_APP_CONFIG',
  {
    providedIn: 'root',
    factory: () => DEFAULT_CORE_APP_CONFIG,
  },
);

export type CoreAppConfigOverrides = Partial<Omit<CoreAppConfig, 'oidc'>> & {
  oidc?: Partial<CoreOidcConfig>;
};

/**
 * Provides this app's core configuration, merged over
 * {@link DEFAULT_CORE_APP_CONFIG} (OIDC fields merge individually).
 * `apiBaseUrl` is normalised to end with '/'.
 */
export function provideCoreAppConfig(
  overrides: CoreAppConfigOverrides,
): Provider {
  const apiBaseUrl = overrides.apiBaseUrl ?? DEFAULT_CORE_APP_CONFIG.apiBaseUrl;
  const config: CoreAppConfig = {
    ...DEFAULT_CORE_APP_CONFIG,
    ...overrides,
    apiBaseUrl: apiBaseUrl.endsWith('/') ? apiBaseUrl : `${apiBaseUrl}/`,
    oidc: { ...DEFAULT_CORE_APP_CONFIG.oidc, ...overrides.oidc },
  };
  return { provide: CORE_APP_CONFIG, useValue: config };
}
