import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:instorekiosk/services/auth/auth_service_base.dart';

/// Guards the contract between the app and Keycloak: Keycloak matches
/// redirect URIs exactly and answers any deviation with
/// "Invalid parameter: redirect_uri" (issue #114), so every redirect URI
/// the app can send must be registered for the `instorekiosk` client in
/// `idp/keycloak/realm-export.json`.
void main() {
  group('AuthConfig', () {
    test('desktop redirect URI is a pinned numeric loopback URI', () {
      final uri = Uri.parse(AuthConfig.desktopRedirectUri);
      // 127.0.0.1 instead of localhost: on Windows localhost may resolve
      // to IPv6 ::1 while the openid_client callback server binds IPv4.
      expect(uri.scheme, 'http');
      expect(uri.host, '127.0.0.1');
      expect(uri.port, AuthConfig.desktopRedirectPort);
      expect(uri.path, '/');
    });

    test('app redirect URIs are registered in the Keycloak realm export',
        () {
      // flutter test runs with the package root as working directory.
      final realmFile = File('../../idp/keycloak/realm-export.json');
      if (!realmFile.existsSync()) {
        markTestSkipped(
            'realm-export.json not found (sparse checkout?) - skipping '
            'app/Keycloak redirect URI consistency check');
        return;
      }

      final realm =
          json.decode(realmFile.readAsStringSync()) as Map<String, dynamic>;
      final clients = (realm['clients'] as List).cast<Map<String, dynamic>>();
      final kiosk = clients.singleWhere(
          (c) => c['clientId'] == AuthConfig.clientId,
          orElse: () => throw StateError(
              'client ${AuthConfig.clientId} missing in realm-export.json'));
      final redirectUris =
          (kiosk['redirectUris'] as List).cast<String>().toSet();
      final webOrigins = (kiosk['webOrigins'] as List).cast<String>().toSet();

      // Exact URIs sent by the native flows.
      expect(redirectUris, contains(AuthConfig.desktopRedirectUri),
          reason: 'desktop loopback redirect URI must be registered');
      expect(redirectUris, contains(AuthConfig.mobileRedirectUri),
          reason: 'mobile custom-scheme redirect URI must be registered');

      // Loopback spelling variants (localhost vs 127.0.0.1, trailing slash)
      // for the desktop callback (4000) and the web build (3002), so a
      // browser resolving/opening either spelling cannot trigger
      // "Invalid parameter: redirect_uri".
      for (final uri in [
        'http://localhost:4000/*',
        'http://localhost:4000/',
        'http://localhost:4000',
        'http://127.0.0.1:4000/*',
        'http://127.0.0.1:4000',
        'http://localhost:3002/*',
        'http://localhost:3002/',
        'http://localhost:3002',
        'http://127.0.0.1:3002/*',
        'http://127.0.0.1:3002/',
        'http://127.0.0.1:3002',
      ]) {
        expect(redirectUris, contains(uri), reason: 'missing $uri');
      }
      for (final origin in [
        'http://localhost:4000',
        'http://127.0.0.1:4000',
        'http://localhost:3002',
        'http://127.0.0.1:3002',
      ]) {
        expect(webOrigins, contains(origin), reason: 'missing $origin');
      }

      // The web build must use authorization code + PKCE like desktop:
      // the implicit flow is disabled for this client, so a web login
      // sending response_type=id_token/token is rejected by Keycloak
      // ("Implicit flow is disabled for the client").
      expect(kiosk['publicClient'], isTrue);
      expect(kiosk['standardFlowEnabled'], isTrue,
          reason: 'authorization-code flow must stay enabled for PKCE');
      expect(kiosk['implicitFlowEnabled'], isFalse,
          reason: 'implicit flow must stay disabled; web uses code + PKCE');

      // Only loopback / custom-scheme URIs for this dev demo client - no
      // broad wildcards and no non-loopback hosts.
      for (final uri in redirectUris) {
        expect(
          uri.startsWith('http://localhost:') ||
              uri.startsWith('http://127.0.0.1:') ||
              uri == AuthConfig.mobileRedirectUri,
          isTrue,
          reason: 'unexpected non-loopback redirect URI: $uri',
        );
      }
    });

    test('docker-compose CORS defaults allow the kiosk web origins', () {
      // The web build (port 3002) calls the backend on
      // http://localhost:8080 cross-origin; without these origins in
      // PPS_CORS_ALLOWED_ORIGINS the browser blocks the price requests
      // ("ClientException: Failed to fetch").
      final composeFile = File('../../docker-compose.yml');
      if (!composeFile.existsSync()) {
        markTestSkipped(
            'docker-compose.yml not found (sparse checkout?) - skipping '
            'CORS origin check');
        return;
      }
      final compose = composeFile.readAsStringSync();
      final corsLine = compose
          .split('\n')
          .singleWhere((l) => l.contains('PPS_CORS_ALLOWED_ORIGINS:'),
              orElse: () =>
                  throw StateError('PPS_CORS_ALLOWED_ORIGINS missing'));
      expect(corsLine, contains('http://localhost:3002'));
      expect(corsLine, contains('http://127.0.0.1:3002'));
    });
  });
}
