import 'dart:convert';
import 'dart:developer' as developer;
import 'package:flutter/foundation.dart' as foundation;
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:openid_client/openid_client_io.dart' as openid;
import 'package:url_launcher/url_launcher.dart';
import 'auth_service_base.dart';

class AuthServiceImpl implements AuthService {
  final FlutterAppAuth _appAuth = const FlutterAppAuth();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  bool _isLoggedIn = false;
  String? _userName;
  String? _organization;
  String? _lastError;

  String? _accessToken;
  String? _refreshToken;
  DateTime? _accessTokenExpiration;

  // All OIDC constants live in AuthConfig (auth_service_base.dart) so the
  // login, refresh and test code share exactly one redirect URI.
  static const String _clientId = AuthConfig.clientId;
  static const String _redirectUri = AuthConfig.mobileRedirectUri;
  static const String _desktopRedirectUri = AuthConfig.desktopRedirectUri;
  static const String _discoveryUrl = AuthConfig.discoveryUrl;

  @override
  bool get isLoggedIn => _isLoggedIn;
  @override
  String? get userName => _userName;
  @override
  String? get organization => _organization;
  @override
  String? get lastError => _lastError;

  @override
  Future<void> init() async {
    _accessToken = await _secureStorage.read(key: 'access_token');
    _refreshToken = await _secureStorage.read(key: 'refresh_token');
    final expirationStr = await _secureStorage.read(key: 'access_token_expiration');
    if (expirationStr != null) {
      _accessTokenExpiration = DateTime.parse(expirationStr);
    }

    if (_refreshToken != null) {
      await refresh();
    }
  }

  @override
  Future<void> login() async {
    _lastError = null;
    try {
      final bool isDesktop = !foundation.kIsWeb &&
          (foundation.defaultTargetPlatform == foundation.TargetPlatform.linux ||
           foundation.defaultTargetPlatform == foundation.TargetPlatform.windows ||
           foundation.defaultTargetPlatform == foundation.TargetPlatform.macOS);

      if (isDesktop) {
        await _loginDesktop();
      } else {
        await _loginMobile();
      }
    } catch (e) {
      // Do not swallow login failures: keep a user-visible message (shown
      // via KioskService.error) and rethrow so callers can react.
      _lastError = 'Login failed: $e';
      developer.log('Login error', error: e);
      rethrow;
    }
  }

  Future<void> _loginMobile() async {
    final AuthorizationTokenResponse? result = await _appAuth.authorizeAndExchangeCode(
      AuthorizationTokenRequest(
        _clientId,
        _redirectUri,
        discoveryUrl: _discoveryUrl,
        scopes: AuthConfig.scopes,
      ),
    );

    if (result != null) {
      await _processAuthResult(result);
    }
  }

  Future<void> _loginDesktop() async {
    final issuer = await openid.Issuer.discover(Uri.parse(AuthConfig.issuerUrl));
    final client = openid.Client(issuer, _clientId);

    // Build the PKCE flow explicitly and pin the redirect URI.
    // Note: passing `redirectUri:` to the Authenticator constructor would
    // silently switch openid_client to the non-PKCE authorization-code
    // flow, so use Authenticator.fromFlow with a PKCE flow instead.
    // The pinned 127.0.0.1 loopback URI avoids Windows resolving
    // `localhost` to IPv6 (::1) while the callback server binds IPv4 only,
    // and it must match a redirect URI of the Keycloak `instorekiosk`
    // client exactly (see idp/keycloak/realm-export.json).
    final flow = openid.Flow.authorizationCodeWithPKCE(
      client,
      scopes: AuthConfig.scopes,
    )..redirectUri = Uri.parse(_desktopRedirectUri);

    final authenticator = openid.Authenticator.fromFlow(
      flow,
      urlLancher: (url) async {
        // Log the authorization URL (contains no tokens) so a Keycloak
        // "Invalid parameter: redirect_uri" error can be diagnosed by
        // comparing its redirect_uri parameter with the realm config.
        developer.log('Opening Keycloak authorization URL: $url');
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          throw Exception('Could not launch authorization URL: $url');
        }
      },
    );

    final credential = await authenticator.authorize();
    final tokenResponse = await credential.getTokenResponse();

    _accessToken = tokenResponse.accessToken;
    _refreshToken = tokenResponse.refreshToken;
    _accessTokenExpiration = tokenResponse.expiresAt;

    await _saveTokens();
    await _fetchUserInfo();
  }

  @override
  Future<void> logout() async {
    _accessToken = null;
    _refreshToken = null;
    _accessTokenExpiration = null;
    _isLoggedIn = false;
    _userName = null;
    _organization = null;

    await _secureStorage.delete(key: 'access_token');
    await _secureStorage.delete(key: 'refresh_token');
    await _secureStorage.delete(key: 'access_token_expiration');
  }

  @override
  Future<String?> getAccessToken() async {
    if (_accessToken == null) return null;

    if (_accessTokenExpiration != null &&
        DateTime.now().isAfter(_accessTokenExpiration!.subtract(const Duration(seconds: 30)))) {
      await refresh();
    }

    return _accessToken;
  }

  @override
  Future<void> refresh() async {
    if (_refreshToken == null) return;

    try {
      final bool isDesktop = !foundation.kIsWeb &&
          (foundation.defaultTargetPlatform == foundation.TargetPlatform.linux ||
           foundation.defaultTargetPlatform == foundation.TargetPlatform.windows ||
           foundation.defaultTargetPlatform == foundation.TargetPlatform.macOS);

      if (isDesktop) {
        // flutter_appauth targets mobile platforms; on desktop refresh via
        // openid_client (the same library used for the desktop login).
        final issuer =
            await openid.Issuer.discover(Uri.parse(AuthConfig.issuerUrl));
        final client = openid.Client(issuer, _clientId);
        final credential = client.createCredential(
          accessToken: _accessToken,
          refreshToken: _refreshToken,
          expiresAt: _accessTokenExpiration,
        );
        final tokenResponse = await credential.getTokenResponse(true);
        _accessToken = tokenResponse.accessToken;
        // Keycloak may rotate the refresh token; keep the old one if the
        // response does not carry a new one.
        _refreshToken = tokenResponse.refreshToken ?? _refreshToken;
        _accessTokenExpiration = tokenResponse.expiresAt;
        await _saveTokens();
        await _fetchUserInfo();
        return;
      }

      final TokenResponse? result = await _appAuth.token(
        TokenRequest(
          _clientId,
          _redirectUri,
          discoveryUrl: _discoveryUrl,
          refreshToken: _refreshToken,
          scopes: AuthConfig.scopes,
        ),
      );

      if (result != null) {
        await _processTokenResult(result);
      } else {
        await logout();
      }
    } catch (e) {
      _lastError = 'Session refresh failed: $e';
      developer.log('Refresh error', error: e);
      await logout();
    }
  }

  Future<void> _processAuthResult(AuthorizationTokenResponse result) async {
    _accessToken = result.accessToken;
    _refreshToken = result.refreshToken;
    _accessTokenExpiration = result.accessTokenExpirationDateTime;

    await _saveTokens();
    await _fetchUserInfo();
  }

  Future<void> _processTokenResult(TokenResponse result) async {
    _accessToken = result.accessToken;
    _refreshToken = result.refreshToken;
    _accessTokenExpiration = result.accessTokenExpirationDateTime;

    await _saveTokens();
    await _fetchUserInfo();
  }

  Future<void> _saveTokens() async {
    await _secureStorage.write(key: 'access_token', value: _accessToken);
    await _secureStorage.write(key: 'refresh_token', value: _refreshToken);
    if (_accessTokenExpiration != null) {
      await _secureStorage.write(key: 'access_token_expiration', value: _accessTokenExpiration!.toIso8601String());
    }
  }

  Future<void> _fetchUserInfo() async {
    if (_accessToken == null) return;

    try {
      // Typically you'd get this from the ID token or a userInfo endpoint
      final discoveryResponse = await http.get(Uri.parse(_discoveryUrl));
      final discoveryData = json.decode(discoveryResponse.body);
      final userInfoEndpoint = discoveryData['userinfo_endpoint'];

      final response = await http.get(
        Uri.parse(userInfoEndpoint),
        headers: {'Authorization': 'Bearer $_accessToken'},
      );

      if (response.statusCode == 200) {
        final userInfo = json.decode(response.body);
        _userName = userInfo['preferred_username'] ?? userInfo['name'];
        _isLoggedIn = true;

        final groups = userInfo['groups'] as List?;
        if (groups != null) {
          final prefix = '/organizations/';
          final orgGroups = groups
              .whereType<String>()
              .where((g) => g.startsWith(prefix))
              .toList();
          orgGroups.sort((a, b) => b.split('/').length - a.split('/').length);
          if (orgGroups.isNotEmpty) {
            _organization = orgGroups.first.substring(prefix.length);
          }
        }
      }
    } catch (e) {
      developer.log('Error fetching user info', error: e);
    }
  }
}

AuthService createAuthService() => AuthServiceImpl();
