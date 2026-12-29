---
name: postman-collection-tester
description: 'Use when running, debugging, or updating the Price Provider Service API Postman collection integration tests with Newman.'
---

# Goal
Run the Postman collection against the Price Provider Service to validate all API endpoints, or update the collection to reflect new API changes and sample data expectations.

# Prerequisites

## 1. Start the Service with the Dev Profile
The Postman collection relies on sample data that is loaded when the Spring Boot service starts with the `dev` profile.

```bash
cd services/applications/priceprovider
./gradlew bootRun --args='--spring.profiles.active=dev'
```

Wait until you see `Started PriceproviderserviceApplication` in the logs before running the collection.

The dev profile enables:
- H2 in-memory database with pre-loaded sample data (channels, groups, organizations, price rows)
- Swagger UI at `http://localhost:8080/swagger-ui.html`
- H2 console at `http://localhost:8080/h2-console`

## 2. Install Newman (CLI runner for Postman collections)

```bash
npm install -g newman newman-reporter-html
```

# Running the Collection

## Full Collection Run

```bash
cd services/applications/priceprovider
newman run postman/pps-postmancollection.json \
  --env-var "baseUrl=http://localhost:8080" \
  --reporters cli,html \
  --reporter-html-export reports/newman/collection-report.html
```

## Run a Specific Folder Only

```bash
newman run postman/pps-postmancollection.json \
  --env-var "baseUrl=http://localhost:8080" \
  --folder "Public Price API" \
  --reporters cli
```

Available folders:
- `Authentication`
- `Health`
- `Units (Admin API)`
- `Languages (Admin API)`
- `Currencies (Admin API)`
- `Price Rows (Admin API)`
- `Public Price API` ← includes `Torque Product Tests (Group Filtering)` and `Rental (Example)` sub-folders
- `Tax Classes (Admin API)`
- `Groups (Admin API)`
- `Organizations (Admin API)`
- `Countries (Admin API)`
- `Channels (Admin API)`
- `App Permissions (Admin API)`
- `App Roles (Admin API)`

## With Timeouts (for slow environments)

```bash
newman run postman/pps-postmancollection.json \
  --env-var "baseUrl=http://localhost:8080" \
  --reporters cli,html \
  --reporter-html-export reports/newman/collection-report.html \
  --timeout-request 60000 \
  --timeout-script 30000
```

# Important Notes

## Single-Run Design
The collection is designed for **a single automated run against a fresh database**. Requests create, update, and delete records, so re-running without restarting the service will cause failures due to changed state (e.g., already-deleted entities, already-created duplicates).

Always restart the service with the `dev` profile to reset the database before a new run.

## Sample Data Dependency
The Public Price API tests and several Admin API tests depend on specific sample data loaded at startup. The collection uses:
- Products: `DEMO-PRODUCT-001`, `DEMO-PRODUCT-002`, `DEMO-PRODUCT-003`
- Channels: `dach-sales-channel`, `euro-sales-channel`, `global-sales-channel`
- Groups: `DEMO-GROUP-STANDARD`, `DEMO-GROUP-PREMIUM`, `DEMO-GROUP-VIP`, `GRP-26-SALE-PROMOTION-*`
- Tax classes: `de-vat-full`, `de-vat-reduced`, `ch-vat-full`, `us-sales-tax`
- Countries: `DE`, `AT`, `CH`, `US`, `GB`, and others

This sample data is defined in:
```
services/applications/priceprovider/src/main/resources/initialize/essential/   ← always loaded (countries, currencies, etc.)
services/applications/priceprovider/src/main/resources/initialize/sample/      ← loaded when dev profile is active (sample-data-on: true)
```

Data files follow the naming convention `{EntityTypeName}.{4-digit-number}.{optional-descriptor}.json`, for example:
- `Language.0010.json`, `Currency.0010.json`, `Country.0010.json` (essential)
- `Channel.0010.json`, `Group.0010.json`, `Organization.0010.json` (sample)
- `PriceRow.0010.DEMO-PRODUCT-001.CHF.SALES_PRICE.json` … `PriceRow.0200.TOOL-TORQUE-50NM.USD.SALES_PRICE.json`, `PriceRow.Rental.json` (sample)

## Adapting Sample Data to Match Collection Expectations
When adding new features (e.g., channel-country pricing), update the sample data files to include the required references. For example:
- Price row data files must include `channelRefs` so they are returned by the channel-based Public Price API
- Tax class entities must include `countryRef` (mandatory field)
- Country entities must exist before they can be referenced in tax classes or channels

## Collection File Location
```
services/applications/priceprovider/postman/pps-postmancollection.json   ← collection with all requests and test scripts
services/applications/priceprovider/postman/pps-environment.json         ← environment file with all pre-configured variables
```

# Updating the Collection (Mandatory per Definition of Done)

When modifying or extending any API endpoint, field, filter, validation, or RBAC rule:

1. Open the collection in Postman or edit `postman/pps-postmancollection.json` directly
2. Ensure all request bodies for entities with mandatory fields include those fields
3. Add both **Happy Path** and **Angry Path** (`400`, `401`, `403`, `404`, `405`, `409`) requests with `pm.test(...)` assertions
4. **Execute with Newman** on a fresh `dev` database to confirm **0 failed assertions**
5. Ensure Unit Tests, Integration/Controller & Security Tests (`./gradlew :test`), Technical Docs, and User/Business Guides are updated in parallel (see [Definition of Done](../../../../commercecommons/.agents/skills/definition-of-done/SKILL.md))

## Key Mandatory Fields per Entity (as of current version)
| Entity      | Mandatory Fields (besides ID)       |
|-------------|-------------------------------------|
| TaxClass    | `taxRate`, `countryRef`             |
| PriceRow    | `taxClassRef`, `priceValue`, `unitRef`, `currencyRef` |
| Unit        | `symbol`, `name` (with mandatory lang) |
| Country     | `isoKey`, `name` (with mandatory lang) |
| Channel     | `id`, `countryRefs`                 |
| Group       | `id`, `name`                        |

# Relevant Resources
- [Definition of Done](../../../../commercecommons/.agents/skills/definition-of-done/SKILL.md)
- [Shared Postman Collection Tester Skill](../../../../commercecommons/.agents/skills/postman-collection-tester/SKILL.md)
- [Postman Collection Guide](../../../../commercecommons/docs/backend/020-development/040-postman.md) – detailed documentation on collection structure, Newman usage, and configuration
- [Public Price API Integration Guide](../../../services/doc/050-service-applications/010-priceprovider/010-public-price-api/010-integration-guide.md)
- [Channels & Countries Business Guide](../../../../commercecommons/docs/backend/030-features/050-channels-countries/010-business-guide.md)
- Newman documentation: <https://www.npmjs.com/package/newman>
- Postman: <https://www.postman.com/>
