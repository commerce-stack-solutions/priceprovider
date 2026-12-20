---
name: entity-creation-update
description: 'Use when creating a new full-stack domain entity or updating an existing entity across backend persistence, service, facade, REST API, and Angular frontend.'
---

# Goal
- Create a fully working full-stack domain entity, from persistence to frontend visualization, or update an existing entity with a new field or relation.
- To achieve this goal, several phases need to be completed to implement the changes.

## Before You Start: Platform vs. Application Decision

Before creating any entity, determine **where it belongs**:

| Entity type | Module |
|------------|--------|
| Reusable core reference data (used by multiple services) | `services/platform/corebusinessentities` |
| RABAC / security concept | `services/platform/coreserviceapp` or `services/platform/commons` |
| Shared utility or base abstraction | `services/platform/commons` |
| Price-specific or application-specific entity | `services/applications/priceprovider` |

**Key rules:**
- Platform modules must **not** import from `priceproviderservice.*`
- Integration tests (`@SpringBootTest`, `@WebMvcTest`) must live in the service application, not in platform modules
- Unit tests (no Spring context) may live in the platform module's test sources
- `MessageKeys` classes in each module contain **only the keys used by that module** — add new keys only to the owning module's `MessageKeys`
- After moving or adding a platform entity, the service application (`PriceProviderServiceApp`) must declare explicit `@EntityScan` covering all `dataaccess` packages from all platform modules

See [Development Guide](../../../services/doc/020-development/010-development-guide.md) for the full module overview.

# Phase 1 - Domain Entity Setup - Data Access Layer
- All core entities and RestEntities are metadata-driven and generated from Class Definition Format (CDF) JSON files.
- Start with the data model (entity) setup / data model changes by editing or creating a CDF JSON file in the appropriate module's `src/main/resources/cdf` directory.
  - Make sure the CDF definition implements `AuditableEntity` and fields `OffsetDateTime createdAt`, `OffsetDateTime lastModifiedAt` exist.
- If required introduce repository / update repository methods / query.
- If you introduce or extend entities with enum also introduce a (NEW ENTITY)TypeEnumConstraint based on `io.commercestacksolutions.commons.dataaccess.dbupdate.AbstractEnumConstraintUpdater`.

## Relevant Resources during this phase
- see [011-development-guide-data-access-layer.md](../../../services/doc/020-development/011-development-guide-data-access-layer.md)
- see [016-cdf-code-generation-guide.md](../../../services/doc/020-development/016-cdf-code-generation-guide.md)

# Phase 2 - Update Service Layer
- introduce or extend an Entity Service that makes use of an interface
  - e.g. public interface MyEntityService extends EntityService<MyEntity>
  - start with a minimal file first when creating new Entity Service
- introduce validators for the Entity on Service Layer as typically required
  - e.g. MyEntityMandatoryFieldsRule, MyEntitReferenceExistsRule, MyEntityAvoidCyclicDependencyRule, MyEntityLocalizedFieldRule

- generate new or update intialdata (only if explicitly required) and sampledata with Setup Dataloader (make sure its referenced in application.yaml or application-dev.yaml)
- create or update unit tests and integration tests

## Relevant Resources during this phase
- see [012-development-guide-service-layer.md](../../../services/doc/020-development/012-development-guide-service-layer.md)

# Phase 3 - Facade Layer, Controller Layer (REST API)
In the next step you plan implement changes to the REST API by using facade layer, RestEntity and Mappers to convert similar to the existing entities

expected API calls for an entity :
- GET /api/admin/(entity-name-plural)/ - get list of entities
- GET /api/admin/(entity-name-plural)/{id} - get entity by id
- DELETE /api/admin/(entity-name-plural)/{id} - delete Entity by id
- PUT /api/admin/(entity-name-plural)/{id} - create or recreate entity (idempotent)
- PATCH /api/admin/(entity-name-plural)/{id} - patch Entity by id (JSONPatch)
- POST /api/admin/(entity-name-plural)/create - create Entity
- POST /api/admin/(entity-name-plural)/bulk-delete - bulk delete the specified entities (max. 100)
- POST /api/admin/(entity-name-plural)/bulk-create-or-update - bulk create or update the specified entities (max. 100), check if smart matching and update by id is required (no natural business key availble, only technical key)

- implement / use ValidationRule for PatchValidator (patch handling) - e.g. for id ImmutableFieldsRule, LocalizedFieldValidationRule, MandatoryFieldsRule
- implement required service methods, required repository methods and JPQ queries
  - use checked exceptions and pass them trough to web / controller level and handle in ExceptionHandlerAdvice where ever possible
- implement $expand feature for GET calls ($meta, $include, $info, $messages)

- create or update web integration tests (controller based tests) (Happy Path and Angry Path Requests)
- update the postmancollection accordingly (Happy Path and Angry Path Requests with validations)

## Relevant Resources during this phase
- see [013-development-guide-facade-layer.md](../../../services/doc/020-development/013-development-guide-facade-layer.md), [014-development-guide-controller-layer.md](../../../services/doc/020-development/014-development-guide-controller-layer.md)

# Phase 4 - Extend REST API with Query Capabilities
make sure the query capabilities work for a new entity too 
- GET /api/admin/(entity-name-plural)/ - get list of entities

- create or update web integration tests (controller based tests) (Happy Path and Angry Path Requests)
- update the postmancollection accordingly (Happy Path and Angry Path Requests) - and please note if you test them run the spring application with the dev profile (this ensures the sample and test data is loaded accordingly)

## Relevant Resources during this phase
- see [020-query-filtering-implementation.md](../../../services/doc/030-features/020-query-filtering-implementation.md)

# Phase 5 - Frontend / App for new Types Group and Organization
introduce updates of the frontend app to support new Types or new field

pages that are required
- list view with:
  - paging
  - sorting
  - filtering
  - delete action button for selected items (bulk-delete)
  - add button
- Detail view 
- Add New Form / Edit Form, with Save, Cancel and Delete Button
- Routes for every page / view (make sure routes exist)
- Link to the listview on menu sidebar and home page

- make use of existing components if possible
  - if you create new form field components make them generally usable 
- make use $meta as expand parameter information on edit form pages / enum selector component

## Relevant Resources during this phase
- see [010-development-guide.md](../../../apps/priceprovider/doc/020-development/010-development-guide.md)

## Translations
Texts in templates (labels, form field names, button labels, Action names, Statuses, page names,etc..) need to be inserted via transloco translation keys. (introduce new translation keys only if really required)
Make use of the [SKILL.md](../translation/SKILL.md)
### Relevant Resources during this phase
- see [030-i18n-guide.md](../../../apps/priceprovider/doc/020-development/030-i18n-guide.md)

