import {
  CORE_APP_CONFIG,
  DEFAULT_CORE_APP_CONFIG,
  provideCoreAppConfig,
} from './core-app-config';

describe('provideCoreAppConfig', () => {
  function providedValue(overrides: Parameters<typeof provideCoreAppConfig>[0]) {
    const provider = provideCoreAppConfig(overrides) as {
      provide: unknown;
      useValue: typeof DEFAULT_CORE_APP_CONFIG;
    };
    expect(provider.provide).toBe(CORE_APP_CONFIG);
    return provider.useValue;
  }

  it('keeps the pricemanager defaults when nothing is overridden', () => {
    expect(providedValue({})).toEqual(DEFAULT_CORE_APP_CONFIG);
  });

  it('applies an app brand, permission prefix and own OIDC client', () => {
    const config = providedValue({
      brand: 'Product | Manager',
      permissionPrefix: 'productdataprovider.admin',
      apiBaseUrl: '/',
      oidc: { clientId: 'productdatamanager-app' },
    });
    expect(config.brand).toBe('Product | Manager');
    expect(config.permissionPrefix).toBe('productdataprovider.admin');
    expect(config.apiBaseUrl).toBe('/');
    expect(config.oidc.clientId).toBe('productdatamanager-app');
    // Shared realm and remaining OIDC fields stay at the defaults.
    expect(config.oidc.issuerUri).toBe(DEFAULT_CORE_APP_CONFIG.oidc.issuerUri);
    expect(config.oidc.scope).toBe(DEFAULT_CORE_APP_CONFIG.oidc.scope);
  });

  it('normalises apiBaseUrl to end with a slash', () => {
    expect(providedValue({ apiBaseUrl: 'http://localhost:8080' }).apiBaseUrl)
      .toBe('http://localhost:8080/');
  });
});
