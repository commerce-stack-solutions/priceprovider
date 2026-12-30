# AGENTS.md

This repository contains the Price Provider service application, the Price Manager frontend app, demo frontends, and deployment configurations:

- subfolder `services/applications/priceprovider/` – Java / Spring Boot backend (`priceprovider`), using Gradle; see [services/AGENTS.md](services/AGENTS.md) and [services/applications/priceprovider/AGENTS.md](services/applications/priceprovider/AGENTS.md)
- subfolder `apps/priceprovider/` – the Price Manager Angular 22 frontend (`pricemanager-app`); see [apps/priceprovider/AGENTS.md](apps/priceprovider/AGENTS.md)
- subfolders `services/platform/` and `apps-libs/` – **documentation stubs only** (shared base modules live in the sibling [`commercecommons`](https://github.com/commerce-stack-solutions/commercecommons) repository)
- subfolder `deployment/k8s/` – Kubernetes deployment using Helm charts (`charts/`, `infrastructure/`, `environments/`) and Argo CD GitOps (`argocd/`); see [README.md](deployment/k8s/README.md) *(transitioning to the shared [`commercedelivery`](https://github.com/commerce-stack-solutions/commercedelivery) repository; kept temporarily until verified there)*

## Base Modules: Referenced from `commercecommons`, Not Copied

- Backend platform modules (`cdf-plugin`, `commons`, `corebusinessentities`, `coreserviceapp`) and frontend base libraries (`core`, `corebusiness`) live in the sibling checkout `../commercecommons/`.
- Backend references them via Gradle `projectDir` / `includeBuild` (`COMMERCE_STACK_PLATFORM_DIR` or `-PcommerceStackPlatformDir` override).
- Frontend consumes built libraries from `../commercecommons/apps-libs/dist/{core,corebusiness}` via `file:` dependencies + `"preserveSymlinks": true` in `angular.json` + `./node_modules/*` tsconfig paths.
- Never copy platform or library code back into `services/platform/` or `apps-libs/`. Base-module changes belong in `commerce-stack-solutions/commercecommons`.

## Build & Run Commands

### Shared Base Libraries (from sibling `commercecommons`)

```bash
cd ../commercecommons/apps-libs
npm ci
npm run build
```

### Frontend (`apps/priceprovider/`)

```bash
cd apps/priceprovider
npm ci
npm start
npm run build
npm test
```

### Backend (`services/applications/priceprovider/`)

```bash
cd services/applications/priceprovider
./gradlew test
./gradlew bootJar
```

## AI Agent Skills

Shared platform AI skills live in the sibling repository `../commercecommons/.agents/skills/`:

- [**Definition of Done**](../commercecommons/.agents/skills/definition-of-done/SKILL.md) *(mandatory for every change: Unit Tests, Integration/Controller & Security Tests, Postman/Newman Tests, Technical Docs, and User Guide)*
- [**Entity Creation & Update**](../commercecommons/.agents/skills/entity-creation-update/SKILL.md)
- [**Query Filtering**](../commercecommons/.agents/skills/query-filtering/SKILL.md)
- [**Bulk Operations**](../commercecommons/.agents/skills/bulk-operations/SKILL.md)
- [**Security & RBAC**](../commercecommons/.agents/skills/security-rbac/SKILL.md)
- [**Angular Components**](../commercecommons/.agents/skills/angular-components/SKILL.md)
- [**Translation**](../commercecommons/.agents/skills/translation/SKILL.md)
- [**Postman Collection Tester (Platform)**](../commercecommons/.agents/skills/postman-collection-tester/SKILL.md)

Price Provider-specific skill in this repository:

- [**Postman Collection Tester (Price Provider)**](.agents/skills/postman-collection-tester/SKILL.md)

## Contribution Guidelines

- **Mandatory Definition of Done:** Every feature or fix MUST extend and execute **Unit Tests**, **Integration/Controller & Security Tests**, and **Postman/Newman Tests** (`postman/pps-postmancollection.json`), and update both **Technical Documentation** and the **User Guide / Business Guides** (see `../commercecommons/.agents/skills/definition-of-done/SKILL.md`).
- Do not invent, refactor, or optimize beyond the scope of your task.
- Always work with the existing codebase and reuse established patterns.
- Follow project-specific conventions and examples as documented in `../commercecommons/docs/` and `services/doc/`.
- For `deployment/k8s/` changes, keep shared Gateway ownership at the environment chart level and use Helm validation from `deployment/k8s/environments/local-dev` before finalizing.
