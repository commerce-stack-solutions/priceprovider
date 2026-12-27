import 'package:openid_client/openid_client_browser.dart';
import 'auth_service_base.dart';

class AuthServiceImpl implements AuthService {
  Authenticator? _authenticator;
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
    final issuer = await Issuer.discover(Uri.parse(AuthConfig.issuerUrl));
    final client = Client(issuer, AuthConfig.clientId);
    _authenticator = Authenticator(client, scopes: AuthConfig.scopes);

    _credential = await _authenticator!.credential;
    if (_credential != null) {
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
  }

  @override
  Future<void> login() async {
    _lastError = null;
    try {
      // The browser flow redirects back to the current page origin, so the
      // realm must allow both http://localhost:3002 and
      // http://127.0.0.1:3002 (see idp/keycloak/realm-export.json).
      _authenticator?.authorize();
    } catch (e) {
      _lastError = 'Login failed: $e';
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    _credential = null;
    _isLoggedIn = false;
    _userName = null;
    _organization = null;
  }

  @override
  Future<String?> getAccessToken() async {
    if (_credential == null) return null;
    final t = await _credential!.getTokenResponse();
    return t.accessToken;
  }

  @override
  Future<void> refresh() async {
    // openid_client handles refresh automatically when calling getTokenResponse if needed
  }
}

AuthService createAuthService() => AuthServiceImpl();
