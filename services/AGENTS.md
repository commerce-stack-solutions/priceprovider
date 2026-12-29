# Java Backend Guidelines

Rules for backend modules in `priceprovider/services/`. Shared platform modules (`cdf-plugin`, `commons`, `corebusinessentities`, `coreserviceapp`) and generic backend documentation live in the sibling `commercecommons` repository (`../../commercecommons/services/` and `../../commercecommons/docs/backend/`).

## Relevant Skills

- [**Entity Creation & Update (Backend Phases 1–4)**](../../commercecommons/.agents/skills/entity-creation-update/SKILL.md#phase-1---domain-entity-setup---data-access-layer)
- [**Query Filtering**](../../commercecommons/.agents/skills/query-filtering/SKILL.md)
- [**Bulk Operations**](../../commercecommons/.agents/skills/bulk-operations/SKILL.md)
- [**Security & RBAC (Backend)**](../../commercecommons/.agents/skills/security-rbac/SKILL.md#backend-implementation)
- [**Postman Collection Tester**](../.agents/skills/postman-collection-tester/SKILL.md)
- [**Translation**](../../commercecommons/.agents/skills/translation/SKILL.md)

## Technology Stack

- Java 25 (LTS), Spring Boot 4.2.1, Gradle 9.9.4 (wrapper)
- Spring Web, Spring Data JPA, PostgreSQL (or configurable DB)
- SpringDoc OpenAPI 3.3.1 (OpenAPI 3.1; springdoc 3.x is the line for Spring Boot 4)

## Module Layout

- `../../commercecommons/services/platform/`: reusable platform modules (`cdf-plugin`, `commons`, `corebusinessentities`, `coreserviceapp`), referenced via `settings.gradle`
- `services/applications/`: deployable Spring Boot services (`priceprovider`)

## Architectural Layers

| Layer | Responsibility | Typical Classes |
| --- | --- | --- |
| `commons` | Shared utilities, interfaces, exception handling | `AbstractMapper`, `RestEntity`, `ExceptionHandlerAdvice` |
| `dataaccess` | Repositories, JPA entities, external REST clients | `*Repository`, `*Entity`, `*Projection` |
| `service` | Domain/business services, validation, import jobs | `*Service`, `*ServiceImpl`, `*ValidationRule` |
| `facade` | DTO mapping, service delegation, response shaping | `*Facade`, `*FacadeService`, `*FacadeImpl`, `*Mapper`, `*RestEntity` |
| `web.controller` | REST controllers, input validation, API contracts | `*Controller`, `*Validator` |

Flow: `Client -> Controller -> Facade -> Service -> Repository` (`Facade` converts `Entity <-> RestEntity` via `Mapper`).

## Core Development Rules

- Use **constructor injection** (no field injection).
- Keep services stateless and focused.
- Never expose JPA entities from facade/web layers; always return `*RestEntity` DTOs.
- Use `@Validated` and `@Valid` for input validation.
- Use lazy loading in persistence; place `@Transactional` at facade or business-service boundaries.
- **Follow Interface Driven Design (IDD):**
  - Services: `*Service` interface + `*ServiceImpl` implementation; inject interfaces, not implementations.
  - Facades: `*FacadeService` / `*Facade` interface + `*FacadeImpl`; controllers depend on the interface.
  - Infrastructure: `Validator<T>` / `EntityValidator<T>`, `PatchValidatorService` / `PatchValidator`, `DataImportManager` / `SetupDataImportManager`, `DatabaseUpdateManager` / `DBUpdateTaskManager`.
- **Mappers:** extend `AbstractMapper<SourceEntity, TargetRestEntity, MappingContext>` and implement `createTarget()` and `convert()`.
- **PatchMapper:** register `PatchMapper<T>` beans via `GenericPatchMapper`, inject into facades, and call `applyPatch(patch, target)` for RFC 6902 JSON Patch.

## Validation & Exception Handling

- Implement domain validation as Spring `@Component` `ValidationRule<T>` beans executed by `EntityValidator<T>` in the service layer.
- Throw `EntityValidationException` with `Message` objects containing `messageKey` (from `MessageKeys`), `parameters`, `fields`, and `type`.
- **Use checked exceptions** (extend `Exception`, not `RuntimeException`) for all domain/business errors.
- Declare exceptions in method signatures and propagate them: `service -> facade -> controller -> ExceptionHandlerAdvice`.
- Do not catch and suppress exceptions in intermediate layers without a concrete reason.
- Standard exceptions: `NotFoundException` (404), `EntityValidationException` (400), `DataIntegrityException` (409), `EntityAlreadyExistsException` (409), `InvalidParameterException` (400), `DataMappingException` (400).
- Never include HTTP status codes, URLs, or technical internals in `Message` objects.

## REST API Summary

- Full specification (response formats, `$expand`, sortable fields, payloads, status codes): [REST API Conventions](../../commercecommons/docs/backend/020-development/017-rest-api-conventions.md).
- Updates use `PATCH /admin/api/{plural}/{id}` (RFC 6902 JSON Patch, `application/json-patch+json`); known-ID creation/replacement uses `PUT /admin/api/{plural}/{id}`; server-generated ID creation uses `POST /admin/api/{plural}/create`.
- Bulk endpoints: `POST /admin/api/{plural}/bulk-create-or-update` (max 100 items; exception: `TaxClassController` currently uses `/create-or-update-all`) and `POST /admin/api/{plural}/bulk-delete`.
- When REST endpoints or schemas change, update OpenAPI annotations and the Postman collection.

## Documentation

- [Price Provider Service Docs](doc/)
- [Shared Backend Platform Docs](../../commercecommons/docs/backend/)
- [Development Guide](../../commercecommons/docs/backend/020-development/010-development-guide.md)
- [Data Access Layer](../../commercecommons/docs/backend/020-development/011-development-guide-data-access-layer.md)
- [Service Layer (IDD & Validation)](../../commercecommons/docs/backend/020-development/012-development-guide-service-layer.md)
- [Facade Layer (Mapper, PatchMapper, `$expand`)](../../commercecommons/docs/backend/020-development/013-development-guide-facade-layer.md)
- [Controller Layer (Exceptions, OpenAPI, PATCH)](../../commercecommons/docs/backend/020-development/014-development-guide-controller-layer.md)
- [CDF Code Generation Guide](../../commercecommons/docs/backend/020-development/016-cdf-code-generation-guide.md)
- [REST API Conventions](../../commercecommons/docs/backend/020-development/017-rest-api-conventions.md)
- [ADR-004: Database Migrations (Flyway), `ddl-auto` & Rollbacks](../../commercecommons/docs/backend/010-architecture/024-adr004-database-migrations-and-ddl-strategy.md)
- [SBOM / CVE Quality Gate](../../commercecommons/docs/backend/020-development/022-sbom-cve-quality-gate.md)
