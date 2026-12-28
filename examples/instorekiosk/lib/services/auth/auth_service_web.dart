import 'dart:developer' as developer;
import 'dart:js_interop';
import 'dart:math';

import 'package:openid_client/openid_client_browser.dart';
import 'package:web/web.dart' as web;

import 'auth_service_base.dart';

/// Web login via the OAuth2 authorization-code flow with PKCE.
///
/// The `Authenticator` helper from `openid_client_browser` is hard-wired to
/// the implicit flow (`response_type=id_token token`), which the Keycloak
/// `instorekiosk` client rejects (`implicitFlowEnabled: false` in
/// `idp/keycloak/realm-export.json`) with "Implicit flow is disabled for
/// the client". So the web flow is built explicitly with
/// [Flow.authorizationCodeWithPKCE], like the desktop flow in
/// `auth_service_stub.dart`.
///
/// A browser redirect reloads the page, so the `state` and the PKCE
/// `code_verifier` generated in [login] are persisted in `localStorage`
/// and restored in [init] when Keycloak redirects back with `?code=...`;
/// without that, the token exchange would use a freshly generated verifier
/// and fail. Both values are removed again after the callback.
class AuthServiceImpl implements AuthService {
  static const String _stateKey = 'instorekiosk:oidc_state';
  static const String _codeVerifierKey = 'instorekiosk:oidc_code_verifier';

  Client? _client;
  Credential? _credential;
  bool _isLoggedIn = false;
  String? _userName;
  String? _organization;
  String? _lastError;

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
    try {
      final client = await _ensureClient();
      final uri = Uri.parse(web.window.location.href);
      final params = uri.queryParameters;

      // Keycloak redirects back with ?error=...&error_description=...
      // (e.g. for a disabled flow or a rejected redirect_uri). Surface it
      // instead of silently returning to the page as if nothing happened.
      if (params.containsKey('error')) {
        final description = params['error_description'];
        _lastError = 'Login failed: ${params['error']}'
            '${description == null || description.isEmpty ? '' : ' - $description'}';
        _clearPendingFlow();
        _stripCallbackParameters(uri);
        return;
      }

      if (!params.containsKey('code')) {
        // Normal page load, no login callback to process.
        return;
      }

      final state = web.window.localStorage.getItem(_stateKey);
      final codeVerifier = web.window.localStorage.getItem(_codeVerifierKey);
      _clearPendingFlow();
      _stripCallbackParameters(uri);
      if (state == null || codeVerifier == null) {
        _lastError = 'Login failed: PKCE state/code verifier missing '
            '(localStorage cleared during login?) - please log in again.';
        return;
      }

      // Rebuild the exact flow started in login(): same state and code
      // verifier, same redirect URI (current page without query/fragment).
      // Scopes are passed once here; the old implicit Authenticator added
      // AuthConfig.scopes on top of its defaults, duplicating them.
      final flow = Flow.authorizationCodeWithPKCE(
        client,
        scopes: AuthConfig.scopes,
        state: state,
        codeVerifier: codeVerifier,
      )..redirectUri = _redirectUri(uri);

      _credential = await flow.callback(params);
      await _loadUserInfo();
    } catch (e) {
      _lastError = 'Login failed: $e';
      developer.log('Web login callback error', error: e);
    }
  }

  @override
  Future<void> login() async {
    _lastError = null;
    try {
      final client = await _ensureClient();

      // Generate state and code verifier ourselves (instead of letting the
      // Flow generate them internally) so they can be persisted across the
      // browser redirect and restored in init().
      final state = _randomString(32);
      final codeVerifier = _randomString(64);
      final flow = Flow.authorizationCodeWithPKCE(
        client,
        scopes: AuthConfig.scopes,
        state: state,
        codeVerifier: codeVerifier,
      )..redirectUri = _redirectUri(Uri.parse(web.window.location.href));

      web.window.localStorage.setItem(_stateKey, state);
      web.window.localStorage.setItem(_codeVerifierKey, codeVerifier);

      // Log the authorization URL (contains no tokens) so Keycloak errors
      // such as "Invalid parameter: redirect_uri" can be diagnosed by
      // comparing its parameters with the realm config. It must carry
      // response_type=code and a code_challenge (PKCE), never
      // response_type=id_token/token (implicit flow, disabled in Keycloak).
      developer.log('Redirecting to Keycloak authorization URL: '
          '${flow.authenticationUri}');
      web.window.location.href = flow.authenticationUri.toString();
    } catch (e) {
      _lastError = 'Login failed: $e';
      developer.log('Web login error', error: e);
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    _credential = null;
    _isLoggedIn = false;
    _userName = null;
    _organization = null;
    _clearPendingFlow();
  }

  @override
  Future<String?> getAccessToken() async {
    if (_credential == null) return null;
    final t = await _credential!.getTokenResponse();
    return t.accessToken;
  }

  @override
  Future<void> refresh() async {
    // The authorization-code flow returns a refresh token, so the access
    // token can be renewed without another browser redirect (the implicit
    // flow used before could not do this). getTokenResponse() also
    // refreshes automatically when the access token has expired.
    if (_credential == null || _credential!.refreshToken == null) return;
    try {
      await _credential!.getTokenResponse(true);
    } catch (e) {
      _lastError = 'Session refresh failed: $e';
      developer.log('Web refresh error', error: e);
    }
  }

  Future<Client> _ensureClient() async {
    final existing = _client;
    if (existing != null) return existing;
    final issuer = await Issuer.discover(Uri.parse(AuthConfig.issuerUrl));
    return _client = Client(issuer, AuthConfig.clientId);
  }

  /// Redirect URI sent to Keycloak: the current page (origin + path)
  /// without query or fragment, e.g. `http://127.0.0.1:3002/` or
  /// `http://localhost:3002/`. Both loopback spellings are registered for
  /// the `instorekiosk` client in `idp/keycloak/realm-export.json`.
  Uri _redirectUri(Uri current) => current.replace(query: '', fragment: '');

  void _clearPendingFlow() {
    web.window.localStorage.removeItem(_stateKey);
    web.window.localStorage.removeItem(_codeVerifierKey);
  }

  /// Removes `?code=...&state=...` (or the error parameters) from the
  /// address bar without reloading, so a page refresh does not replay the
  /// one-time authorization code.
  void _stripCallbackParameters(Uri uri) {
    web.window.history
        .replaceState(''.toJS, '', _redirectUri(uri).toString());
  }

  Future<void> _loadUserInfo() async {
    final userInfo = await _credential!.getUserInfo();
    _isLoggedIn = true;
    _userName = userInfo.preferredUsername ?? userInfo.name;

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

  /// Random string from the RFC 7636 unreserved characters, suitable as
  /// PKCE `code_verifier` (43-128 chars) and as `state`.
  String _randomString(int length) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
    final random = Random.secure();
    return List.generate(length, (_) => chars[random.nextInt(chars.length)])
        .join();
  }
}

AuthService createAuthService() => AuthServiceImpl();
