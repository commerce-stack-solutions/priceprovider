# PriceProvider Service Application

App-specific guidelines for `services/applications/priceprovider/`. Shared backend rules (architecture, IDD, validation, exception handling, REST principles) live in [services/AGENTS.md](../../AGENTS.md).

## Package & Project Structure

```text
services/applications/priceprovider/
├── src/main/java/io/commercestacksolutions/priceproviderservice/
│   ├── dataaccess/
│   ├── facade/
│   ├── service/
│   └── web/controller/
├── src/main/resources/
│   ├── application.yml
│   └── initialize/                 # JSON seed/demo data for startup importers
├── postman/pps-postmancollection.json
├── build.gradle
└── gradlew
```

## Relevant Skills

- [**Entity Creation & Update (Backend Phases 1–4)**](../../../../commercecommons/.agents/skills/entity-creation-update/SKILL.md#phase-1---domain-entity-setup---data-access-layer)
- [**Query Filtering**](../../../../commercecommons/.agents/skills/query-filtering/SKILL.md)
- [**Bulk Operations**](../../../../commercecommons/.agents/skills/bulk-operations/SKILL.md)
- [**Security & RBAC (Backend)**](../../../../commercecommons/.agents/skills/security-rbac/SKILL.md#backend-implementation)
- [**Postman Collection Tester**](../../../.agents/skills/postman-collection-tester/SKILL.md)
- [**Translation**](../../../../commercecommons/.agents/skills/translation/SKILL.md)

## Data Initialization & Setup

- Implement `EntityService<T>` in entity services and extend `AbstractSetupDataImporter<T>` for loaders.
- Place initialization JSON files in `src/main/resources/initialize/` and configure priority order for dependencies.
- See [Development Guide – Data Initialization](../../../../commercecommons/docs/backend/020-development/011-development-guide-data-access-layer.md#data-initialization).

## API & Postman Maintenance

- Update OpenAPI annotations on controllers/`RestEntity` classes and keep `postman/pps-postmancollection.json` in sync when API endpoints or schemas change.
- For full REST conventions, sortable fields, `$expand` paths, and payload examples, see [REST API Conventions](../../../../commercecommons/docs/backend/020-development/017-rest-api-conventions.md).
- For running integration tests with Newman, see the [Postman Collection Tester Skill](../../../.agents/skills/postman-collection-tester/SKILL.md) and [Postman Guide](../../../../commercecommons/docs/backend/020-development/040-postman.md).
