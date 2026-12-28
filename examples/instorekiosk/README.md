# In-Store Kiosk Demo (Flutter, experimental)

A minimal Flutter-based in-store kiosk example that consumes the Price Provider public API.

## Features

- Product selection (SKU selector)
- Quantity input with dynamic price update
- Clean separation of concerns (Models, Repositories, Services, Widgets)
- Keycloak login for organization-scoped pricing (Web and native desktop/mobile)
- Simple and clean Material UI

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- Running Price Provider service (localhost:8080)
- Running Keycloak (localhost:8081)

### Linux Dependencies
For Linux builds, the `libsecret` library is required for secure storage:
```bash
sudo apt-get update
sudo apt-get install libsecret-1-dev
```

## Run The App

You can run this demo as a Linux (tested), Windows (tested) or Mac (maybe, not tested) application:

```bash
flutter run
```

## Project Structure

- `lib/models/`: Data models for Product and Price.
- `lib/repositories/`: Data access layer for calling the Price Provider API.
- `lib/services/`: Business logic and state management using `ChangeNotifier` and `provider`.
- `lib/pages/`: UI pages and main layout.
- `lib/widgets/`: Reusable UI components.

## Login / Keycloak (Windows)

The native desktop build (Windows/Linux/macOS) logs in through the system
browser using the OAuth2 authorization-code flow with PKCE. The app starts a
local loopback HTTP server and Keycloak redirects back to it:

- Desktop redirect URI (pinned in `lib/services/auth/auth_service_base.dart`,
  `AuthConfig.desktopRedirectUri`): `http://127.0.0.1:4000/`
  - The numeric loopback address is used on purpose: on Windows `localhost`
    may resolve to the IPv6 address `::1`, while the callback server binds
    IPv4 only, so the browser callback would never reach the app.
- Web build redirect URI: the page origin, e.g. `http://localhost:3002/` or
  `http://127.0.0.1:3002/` (both spellings are registered). The web build
  uses the same authorization-code flow with PKCE as the desktop build
  (`Flow.authorizationCodeWithPKCE` in
  `lib/services/auth/auth_service_web.dart`); the `Authenticator` helper
  from `openid_client_browser` only supports the implicit flow, which is
  disabled for the `instorekiosk` client (`implicitFlowEnabled: false`) and
  was rejected by Keycloak with "Implicit flow is disabled for the client".
  `state` and the PKCE `code_verifier` are kept in `localStorage` across the
  browser redirect and removed after the callback.
- Mobile redirect URI: `io.commercestacksolutions.instorekiosk://login-callback`

Keycloak matches redirect URIs **exactly**. All loopback spelling variants
(`localhost` vs `127.0.0.1`, with/without trailing slash) for ports 4000 and
3002 are registered for the `instorekiosk` client in
`idp/keycloak/realm-export.json`; `test/auth_config_test.dart` guards that
the app and the realm export stay in sync.

### Web build: CORS origins for the backend

The web build runs on port 3002 (`server.js`) and calls the backend on
`http://localhost:8080` cross-origin. The default
`PPS_CORS_ALLOWED_ORIGINS` in the root `docker-compose.yml` therefore
includes both kiosk origins:

```
http://localhost,http://localhost:4200,http://localhost:3002,http://127.0.0.1:3002
```

If you override `PPS_CORS_ALLOWED_ORIGINS`, keep
`http://localhost:3002,http://127.0.0.1:3002` in the list, otherwise the
browser blocks the price requests (`ClientException: Failed to fetch`).
After changing the value, recreate the backend container so it picks up
the new environment: `docker compose up -d service`.

### After changing the realm export: recreate the Keycloak container

Keycloak imports the realm only when the container is created
(`start-dev --import-realm`). A plain restart does **not** pick up changes
to `idp/keycloak/realm-export.json`. Recreate the container instead:

```bash
docker compose up --force-recreate keycloak
# or: docker compose down && docker compose up
```

### Troubleshooting: "Invalid parameter: redirect_uri"

1. Recreate the Keycloak container as above (most common cause: the running
   Keycloak still has the old client configuration).
2. In the Keycloak admin console (http://localhost:8081, realm
   `priceprovider`, client `instorekiosk`) check the registered redirect
   URIs against `idp/keycloak/realm-export.json`.
3. Compare with the URI the app actually sent: the desktop login logs the
   full authorization URL (`Opening Keycloak authorization URL: ...`, no
   tokens) - check its URL-decoded `redirect_uri` parameter.
4. Make sure nothing else already listens on port 4000, and that the
   browser can reach `http://127.0.0.1:4000/` after login.

### Troubleshooting: web login / CORS

- "Implicit flow is disabled for the client" (redirect back with
  `#error=unauthorized_client` or `?error=...`): an old web build still
  using the implicit flow. Rebuild the web app (`flutter build web`); the
  authorization URL logged in the browser console must contain
  `response_type=code` and `code_challenge=...`, and each scope
  (`openid profile email`) exactly once.
- Prices do not load in the web build (`ClientException: Failed to
  fetch`): check the CORS origins above and that the backend container
  was recreated after changing them.
