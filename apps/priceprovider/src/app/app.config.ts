import {
  ApplicationConfig,
  provideBrowserGlobalErrorListeners,
  provideZonelessChangeDetection
} from '@angular/core';
import { provideRouter } from '@angular/router';
import { provideHttpClient, withInterceptors } from '@angular/common/http';
import { provideOAuthClient } from 'angular-oauth2-oidc';
import {
  coreAuthInterceptor,
  provideCoreAppConfig,
  provideCoreAppInitializers,
  provideCoreTransloco
} from 'core';

import { routes } from './app.routes';
import { environment } from './environments/environment';

export const appConfig: ApplicationConfig = {
  providers: [
    provideBrowserGlobalErrorListeners(),
    provideZonelessChangeDetection(),
    provideRouter(routes),
    provideHttpClient(withInterceptors([coreAuthInterceptor])),
    provideOAuthClient(),
    provideCoreAppConfig({
      brand: 'price|manager',
      permissionPrefix: 'priceprovider.admin',
      apiBaseUrl: environment.apiBaseUrl,
      oidc: {
        ...environment.oidc,
        altClientId: 'priceproviderservice'
      },
    }),
    provideCoreTransloco({ defaultLang: 'en', fallbackLang: 'en' }),
    ...provideCoreAppInitializers(),
  ]
};
