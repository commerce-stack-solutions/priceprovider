# REST API Conventions

This guide documents the shared REST API contract used across backend platform and application services.

For controller implementation, OpenAPI annotations, and PATCH examples, see [Development Guide – Controller Layer](014-development-guide-controller-layer.md). For `$expand` and mapper implementation, see [Development Guide – Facade Layer](013-development-guide-facade-layer.md).

## URL Patterns

- `/api/{domain-entity-plural}/{id}` – single entity by ID
- `/api/{domain-entity-plural}/{id-part-1}/{id-part-2}/.../{id-part-n}` – composite key access
- Admin API endpoints are exposed under `/admin/api/{domain-entity-plural}/...`

## HTTP Method Semantics

| Method | Purpose | Notes |
| --- | --- | --- |
| `GET` | Retrieve a resource or list of resources | Returns `200 OK` on success, `404 Not Found` if missing |
| `PUT` | Create or fully replace a resource | Use when ID is known/defined by consumer; idempotent; ID only in URL path (not in request body); returns `200 OK` (or `201 Created`) |
| `PATCH` | Partially update a resource | Preferred method for updates; RFC 6902 JSON Patch (`application/json-patch+json`); ID only in URL path; returns `200 OK`, `400 Bad Request`, or `404 Not Found` |
| `DELETE` | Remove a resource | ID in URL path; returns `204 No Content`, `404 Not Found`, or `409 Conflict` |
| `POST` | Create entities or perform custom actions | Always use a descriptive verb in URL: `/create`, `/bulk-create-or-update` (max 100 items), `/bulk-delete`; returns `200 OK` (or `201 Created`), `400 Bad Request`, or `409 Conflict` |

## REST Entity Structure

### Single Entity Response

```json5
{
  "id": /* identifier type or entity-reference-type */,
  "entityField1": /* field type */,
  "entityField2": /* field type */,
  "$info": { /* Optional metadata, e.g. calculated or derived fields */ },
  "$includes": { /* Optional embedded or related data */ },
  "$messages": [ /* Optional informational or warning messages */ ]
}
```

### List Response

```json5
{
  "items": [ /* Array of REST entity objects */ ],
  "$info": {
    "paging": {
      "page": 0,          // Current page number (0-based)
      "page-size": 10,    // Number of items per page
      "total-items": 24,  // Total number of items across all pages
      "total-pages": 3    // Total number of pages
    },
    "sorting": {          // Optional: present only when sorting is applied
      "sort-by": ["field1", "field2"],
      "sort-direction": "asc" // "asc" or "desc"
    }
  },
  "$includes": { /* Optional embedded or related data */ },
  "$messages": [ /* Optional informational or warning messages */ ]
}
```

### Query Parameters for List Endpoints

- `page` (optional, default: `0`) – 0-based page number
- `page-size` (optional, default: `10`) – number of items per page
- `sort-by` (optional) – field name(s) to sort by (repeatable for multi-field sorting)
- `sort-direction` (optional, default: `asc`) – `asc` or `desc`

Examples:

```text
GET /api/units?page=0&page-size=10
GET /api/units?page=1&page-size=20&sort-by=symbol&sort-direction=desc
GET /api/units?sort-by=symbol&sort-by=factor&sort-direction=asc
```

### Sortable Fields by Endpoint

**Units (`/api/units`)**
- `symbol` – Unit symbol (e.g., `"m"`, `"kg"`, `"l"`)
- `name` – Unit name (localized, uses default locale)
- `measure` – Measurement type (e.g., `"length"`, `"mass"`, `"volume"`)
- `baseUnitRef` – Base unit reference
- `factor` – Conversion factor to base unit

**Price Rows (`/api/pricerows`)**
- `id` – Price row ID
- `pricedResourceId` – Resource identifier
- `priceValue` – Price amount
- `minQuantity` – Minimum quantity
- `unitRef.symbol` – Unit symbol (for sorting by associated unit)
- `currency` – Currency code (e.g., `"EUR"`, `"USD"`)
- `taxIncluded` – Tax inclusion flag (boolean)
- `validFrom` – Valid from timestamp
- `validTo` – Valid to timestamp
- `customerId` – Customer identifier

## RestEntity ID & Reference Conventions

- **Single ID entities**: Use `id` in RestEntity (e.g., `PriceRowRestEntity.id` maps to `PriceRowEntity.id`).
- **String-based primary keys**: Use the semantic field name matching the DB (e.g., `UnitRestEntity.symbol`, `CurrencyRestEntity.currencyKey`).
- **Composite keys**: Define a composite ID class and use `id` of that type in RestEntity.
- **Entity references**: Name reference fields `{domainEntity}Ref` (e.g., `unitRef`, `currencyRef`, `taxClassRef`) containing the target entity's identifier value.

## Expanding Response Data with `$expand`

By default, no optional metadata or related entities are included unless requested via `$expand`. Multiple comma-separated paths are supported; parent paths include child paths; `all` expands everything.

**Supported paths for Price Rows (`/api/pricerows` and `/api/pricerows/{id}`):**
- `$info` – all `$info` metadata
- `$info.taxation` – taxation calculation details (`taxValue`, `taxRate`, `taxIncludedInfo`)
- `$includes` – all related entities
- `$includes.unit` – full unit details (`symbol`, `name`, `measure`, `baseUnitRef`, `factor`)
- `$includes.currency` – full currency details (`code`, `name`, `symbol`)
- `$includes.taxClass` – full tax class details (`taxClass`, `taxRate`, `description`)
- `all` – all available `$info` and `$includes` data

Examples:

```text
GET /api/pricerows/1?$expand=$info.taxation
GET /api/pricerows/1?$expand=$includes.unit
GET /api/pricerows/1?$expand=all
GET /api/pricerows?page=0&page-size=10&$expand=$info.taxation,$includes.unit
```

Mappers check paths using `context.shouldExpand(path)`. See [Facade Layer – `$expand` Feature](013-development-guide-facade-layer.md#expand-feature) for response examples.

## Payload Guidelines

### PUT (`PUT /api/{domain-entity-plural}/{id}`)

- Include all required domain fields; do **not** include `id`, `$info`, or `$includes` in the request body.
- Must be idempotent.

### PATCH (`PATCH /api/{domain-entity-plural}/{id}`)

- `Content-Type: application/json-patch+json`
- Body is an array of RFC 6902 operations (`add`, `remove`, `replace`, `copy`, `move`, `test`), supporting nested paths including map fields (e.g., `/name/en`).
- Do **not** include `id` in the request body.
- See [Controller Layer – PATCH Examples](014-development-guide-controller-layer.md#patch-request-examples).

### POST

1. **Single entity creation** (server-generated ID):
   `POST /api/{domain-entity-plural}/create` (do **not** include `id` in body)
2. **Bulk create or update** (max 100 items, ID allowed in body for updates):
   `POST /api/{domain-entity-plural}/bulk-create-or-update`
3. **Bulk delete**:
   `POST /api/{domain-entity-plural}/bulk-delete`

## HTTP Status Codes & Error Responses

- `200 OK` – Success with response body
- `201 Created` – Resource created (optional alternative to `200` for `POST /create`)
- `204 No Content` – Success without body (typically `DELETE`)
- `400 Bad Request` – Invalid request, validation error, business rule violation, or batch size exceeded
- `404 Not Found` – Resource does not exist
- `409 Conflict` – Unique/foreign-key constraint conflict

Status codes belong **only** in HTTP response headers. Error messages in `$messages` must describe the issue and affected `fields` without HTTP status codes, URLs, or technical internals.

## OpenAPI Documentation

When REST endpoints or request/response schemas change:
1. Update OpenAPI annotations in controller and `RestEntity` classes.
2. Update the Postman collection (`services/applications/priceprovider/postman/pps-postmancollection.json`).

Interactive docs when running locally:
- Swagger UI: `http://localhost:8080/swagger-ui.html`
- OpenAPI JSON / YAML: `http://localhost:8080/v3/api-docs` / `http://localhost:8080/v3/api-docs.yaml`
