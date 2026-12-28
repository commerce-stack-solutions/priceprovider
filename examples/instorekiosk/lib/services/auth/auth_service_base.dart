/// Single source of truth for the kiosk OIDC configuration.
///
/// The desktop redirect URI is pinned to the numeric loopback address
/// `127.0.0.1` instead of `localhost`: on Windows `localhost` may resolve
/// to the IPv6 address `::1`, while the loopback HTTP server started by
/// `openid_client` binds IPv4 only, so the browser callback never reaches
/// the app. Keycloak also matches redirect URIs exactly, so the URI sent
/// by the app and the URIs registered for the `instorekiosk` client in
/// `idp/keycloak/realm-export.json` must stay in sync (guarded by
/// `test/auth_config_test.dart`).
class AuthConfig {
  AuthConfig._();

  static const String clientId = 'instorekiosk';
  static const String issuerUrl = 'http://localhost:8081/realms/priceprovider';
  static const String discoveryUrl =
      'http://localhost:8081/realms/priceprovider/.well-known/openid-configuration';
  static const List<String> scopes = ['openid', 'profile', 'email'];

  /// Redirect URI for the native desktop (Windows/Linux/macOS) loopback flow.
  static const String desktopRedirectUri = 'http://127.0.0.1:4000/';

  /// Port of the local loopback server that receives the desktop callback.
  static const int desktopRedirectPort = 4000;

  /// Redirect URI for the mobile (Android/iOS) custom-scheme flow.
  static const String mobileRedirectUri =
      'io.commercestacksolutions.instorekiosk://login-callback';
}

abstract class AuthService {
  bool get isLoggedIn;
  String? get userName;
  String? get organization;

  /// Last login/refresh error, surfaced in the UI instead of being swallowed.
  String? get lastError;

  Future<void> init();
  Future<void> login();
  Future<void> logout();
  Future<String?> getAccessToken();
  Future<void> refresh();
}

AuthService createAuthService() => throw UnsupportedError('Cannot create AuthService without dart:html or dart:io');
