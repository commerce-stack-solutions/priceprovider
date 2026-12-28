# AGENTS.md
This repository contains sub-projects and deployment configurations:

- subfolder `services/` – Java / Spring Boot backend (platform modules + `applications/priceprovider/`), using Gradle; see [services/AGENTS.md](services/AGENTS.md) for shared backend rules and [services/applications/priceprovider/AGENTS.md](services/applications/priceprovider/AGENTS.md) for app-specific details
- subfolder `apps/priceprovider/` – the pricemanager app is an Angular frontend using Node.js and Bootstrap; see [apps/priceprovider/AGENTS.md](apps/priceprovider/AGENTS.md) for frontend rules
- subfolder `apps-libs/` – shared Angular libraries (`core`, `corebusiness`); see [apps-libs/AGENTS.md](apps-libs/AGENTS.md) for library rules and build order
- subfolder `deployment/k8s/` – Kubernetes deployment using Helm charts (`charts/`, `infrastructure/`, `environments/`) and Argo CD GitOps (`argocd/`), see [README.md](deployment/k8s/README.md) for detailed chart architecture, deployment options, and values customization.

Each project follows modern best practices and is structured for scalability, maintainability, and developer productivity.

## Frontend Workspace Build/Run Commands

The Angular workspace root is `apps/priceprovider/` and includes:
- app project: `pricemanager-app`
- shared library projects: `core`, `corebusiness` (sources in `apps-libs/`)

Run all Angular commands from:

```bash
cd apps/priceprovider
```

Typical commands:

```bash
npm ci
npm start
npm run build
npm run ng -- build core
npm run ng -- build corebusiness
```

When changes span app + shared libraries, build libraries before app:

```bash
npm run ng -- build core && npm run ng -- build corebusiness && npm run build
```

Verified sequence from a clean checkout:

```bash
cd apps/priceprovider
npm ci
npm run ng -- build core
npm run ng -- build corebusiness
npm run build
```

`corebusiness` depends on `core`; build `core` first when touching libraries.

## Module and Application Overview

This repository is organized into a clean, decoupled architecture separating the frontend client application from backend service and reusable platform modules:

### 1. Frontend Client Application
- **`apps/priceprovider/`** (Price Manager App): A standalone, modern web application built with Angular 22, TypeScript 6, and Bootstrap CSS. Consumes the backend API to provide a comprehensive management interface for pricing operations. Contains an end-to-end test suite implemented with Playwright following the Page Object Model (POM) pattern.
- **`apps-libs/`**: Shared Angular libraries extracted from the app workspace for reuse in other applications.

### 2. Backend Modules & Service Applications (`services/`)
Structured as a multi-module platform-to-application design to promote code reusability, modularity, and future support for multiple separated services:

- **Platform Layer (`platform/`)**: Reusable components, plugins, and libraries that form the foundational stack for all application services:
  - **`platform/cdf-plugin/`**: A custom Gradle plugin providing Common Definition Format (CDF) code generation. Generates JPA entities and schemas from build-time definition files.
  - **`platform/commons/`**: Shared core library containing foundational utility classes, exception definitions, abstract mapper base classes, and request/response interceptors.
  - **`platform/corebusinessentities/`**: Encapsulates core business master data (e.g., `Unit`, `Currency`, `TaxClass`, `Group`, `Organization`, and `Language`) including their persistence mappings, business validations, mapper classes, and REST endpoint controllers.
  - **`platform/coreserviceapp/`**: Standard security module implementing application-level authentication, authorization (roles & permissions config), and endpoint security.

- **Application Layer (`applications/`)**: Deployable service applications that bundle reusable platform capabilities with specific business logic:
  - **`applications/priceprovider/`**: A fully functional, standalone Spring Boot backend service. It implements specific pricing domain models (like `PriceRowEntity`), handles bulk create/update operations, secures endpoints, and exposes administrative and public pricing APIs. Dependending on `platform/` modules, it compiles and runs as an independent microservice.

## AI Agent Skills

To ensure consistency and quality in complex tasks, several specialized skills are located in `.agents/skills/` (using the open Agent Skills format) and should be consulted when performing relevant tasks:

- [**Entity Creation & Update**](.agents/skills/entity-creation-update/SKILL.md): Comprehensive guide for implementing new domain entities or updating existing ones across all layers (persistence, service, facade, REST API, and frontend).
- [**Query Filtering**](.agents/skills/query-filtering/SKILL.md): Adding Lucene-like query filtering support to entity endpoints in the backend service.
- [**Bulk Operations**](.agents/skills/bulk-operations/SKILL.md): Implementing bulk create-or-update operations with smart field matching or natural key matching.
- [**Security & RBAC**](.agents/skills/security-rbac/SKILL.md): Implementing role-based access control, JWT authentication, and organization-scoped data access.
- [**Angular Components**](.agents/skills/angular-components/SKILL.md): Developing modern Angular components using signals, standalone components, and reusable UI patterns.
- [**Postman Collection Tester**](.agents/skills/postman-collection-tester/SKILL.md): Instructions for running and maintaining integration tests using Newman and the project's Postman collection.
- [**Translation**](.agents/skills/translation/SKILL.md): Guidelines and tasks for managing multi-language support in both the backend and frontend.

## Contribution Guidelines

- Do not invent, refactor, or optimize beyond the scope of your task.
- Always work with the existing codebase and reuse established patterns.
- Follow project-specific conventions and examples as documented.
- Consistency and alignment with the defined architecture take priority over personal preferences.
- For `deployment/k8s/` changes, keep shared Gateway ownership at the environment chart level and use Helm validation from `deployment/k8s/environments/local-dev` before finalizing.
