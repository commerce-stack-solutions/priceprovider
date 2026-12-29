# Price Provider Service and Price Manager App

This repository contains the backend service and frontend application for the Price Provider project.

## Price Provider Service
location: `services/applications/priceprovider/**` (platform base modules referenced from sibling `../commercecommons/services/platform/**`)

A Java/Spring Boot backend that provides a RESTful API for managing and retrieving price information. Shared platform modules (`cdf-plugin`, `commons`, `corebusinessentities`, `coreserviceapp`) live in the central [`commercecommons`](https://github.com/commerce-stack-solutions/commercecommons) repository. For more details, see the [priceprovider README](services/applications/priceprovider/README.md).

## Price Manager App
location: `apps/priceprovider/**` (shared Angular libraries referenced from sibling `../commercecommons/apps-libs/**`)

An Angular frontend application that consumes the price provider API to display and manage pricing data. For more details, see the [app README](apps/priceprovider/README.md).

### Workspace layout (sibling checkout)

Check out `commercecommons` next to `priceprovider`:

```text
<workspace>/
  commercecommons/   # shared platform modules, Angular base libraries, docs & AI skills
  priceprovider/     # this repository
```

### Build and run Angular app + shared libraries

Build the shared base libraries (`core`, `corebusiness`) in `commercecommons` first:

```bash
cd ../commercecommons/apps-libs
npm ci
npm run build
```

Then install, run, or build the Price Manager App from `apps/priceprovider`:

```bash
cd apps/priceprovider
npm ci
npm start        # local dev server
npm run build    # production build
npm test         # unit tests
```

## Module and Application Overview

This repository is organized into a clean, decoupled architecture separating the frontend client application from the backend service, while referencing shared platform modules from [`commercecommons`](https://github.com/commerce-stack-solutions/commercecommons):

### 1. Frontend Client Application
- **`apps/priceprovider/`** (Price Manager App): A standalone, modern web application built with Angular 22.3, TypeScript 6.0, Node.js 26 LTS, and Bootstrap CSS. Consumes the backend API to provide a comprehensive management interface for pricing operations. Contains an end-to-end test suite implemented with Playwright following the Page Object Model (POM) pattern.
- **`../commercecommons/apps-libs/`**: Shared Angular base libraries (`core`, `corebusiness`) consumed via `file:` dependencies and `preserveSymlinks`.

### 2. Backend Service & Shared Platform Modules
- **Shared Platform Layer (`../commercecommons/services/platform/`)**: Reusable components, plugins, and libraries referenced via Gradle `projectDir` / `includeBuild`:
  - **`cdf-plugin/`**: Custom Gradle plugin providing Common Definition Format (CDF) code generation.
  - **`commons/`**: Shared core library containing utilities, exceptions, abstract mappers, and interceptors.
  - **`corebusinessentities/`**: Core business master data (`Unit`, `Currency`, `TaxClass`, `Group`, `Organization`, `Language`, `Country`, `Channel`).
  - **`coreserviceapp/`**: Standard RBAC/security module (`AppRole`, `AppPermission`).

- **Application Layer (`services/applications/`)**:
  - **`services/applications/priceprovider/`**: Deployable Spring Boot backend service implementing pricing domain models (`PriceRowEntity`), bulk operations, and administrative/public pricing APIs.

For development guidelines, architectural conventions, and AI skills, refer to `AGENTS.md` and the sibling [`commercecommons`](https://github.com/commerce-stack-solutions/commercecommons) repository.

## Local toolchain prerequisites

- Sibling checkout of [`commercecommons`](https://github.com/commerce-stack-solutions/commercecommons) next to `priceprovider` (or set `COMMERCE_STACK_PLATFORM_DIR` for backend builds).
- Backend: JDK 25 (LTS). Gradle 9.9.4 is provided by the checked-in wrapper (`./gradlew`); no local Gradle installation is required.
- Frontend: Node.js 26 LTS (see `apps/priceprovider/.nvmrc`, e.g. `nvm use`) with the bundled npm. TypeScript stays on 6.0.3 because Angular 22 requires `>=6.0 <6.1`.

## Quick Start (Build & Run Dev Environment)

The fastest way to get the entire stack running from a fresh clone is to use the all-in-one script at the repository root.

**Prerequisites:** Docker Desktop must be installed and running, and `commercecommons` must be checked out next to `priceprovider`.

Linux / macOS:

```bash
./build-and-run-devenv.sh
```

Windows (cmd.exe):

```cmd
build-and-run-devenv.bat
```

The script will:
1. Verify that Docker Desktop is running.
2. Check whether Node.js / npm is available (optional – used for example frontends).
3. Build a local dev Docker image for the **Price Provider Service** (`price-provider-service:0.0.0-SNAPSHOT`).
4. Build a local dev Docker image for the **Price Manager App** (`price-manager-app:0.0.0-SNAPSHOT`).
5. Start the full stack with `docker compose` (PostgreSQL, Keycloak, service, app).
6. If Node.js / npm is available, install dependencies and start the example frontends in the background.

After the script completes the following endpoints are available:

| Service                 | URL                      |
|-------------------------|--------------------------|
| Price Manager App       | http://localhost         |
| Price Provider API      | http://localhost:8080    |
| Keycloak (IdP)          | http://localhost:8081    |
| Shop Frontend (demo)    | http://localhost:3000 *(requires Node.js)* |
| Rental Frontend (demo)  | http://localhost:3001 *(requires Node.js)* |
| In-Store Kiosk (demo)   | http://localhost:3002 *(requires Flutter / Node.js)* |

To stop the stack run `docker compose down`.

## Examples

- [Shop Frontend (HTML/JS)](examples/shopfrontend/README.md) – A minimal shop demo using standard web technologies.
- [Rental Frontend (HTML/JS)](examples/rentalfrontend/README.md) – A demo for rental-specific pricing.
- [In-Store Kiosk (Flutter, experimental)](examples/instorekiosk/README.md) – A cross-platform kiosk application built with Flutter. (Linux, Windows, Mac?)

## CI / Quality Gates

- **PR Tests** (`.github/workflows/pr-tests.yml`): backend and frontend tests on pull requests against `develop`.
- **SBOM / CVE Quality Gate** (`.github/workflows/sbom-cve.yml`): generates CycloneDX SBOMs for backend (Gradle `runtimeClasspath`) and frontend (npm production dependencies) and scans them for known CVEs with Grype. The gate requires **CVSS < 7.0** and fails on any high/critical finding. Details: [SBOM / CVE Quality Gate](../commercecommons/docs/backend/020-development/022-sbom-cve-quality-gate.md).
