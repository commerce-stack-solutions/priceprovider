# Price Provider Service Documentation

This directory holds **Price Provider-specific** backend documentation.

Generic platform architecture, development guides, ADRs, security, query filtering, RBAC, permission selectors, API conventions, and SBOM/CVE documentation live in the central [`commercecommons`](https://github.com/commerce-stack-solutions/commercecommons) repository (`../commercecommons/docs/backend/`).

## Price Provider-Specific Documentation

- [Bulk Update of Price Rows](030-features/030-bulk-update-pricerows.md) — Smart field-matching bulk create/update for `PriceRow`
- [Public Price API — Integration Guide](050-service-applications/010-priceprovider/010-public-price-api/010-integration-guide.md) — External consumer guide
- [Public Price API — Developer Guide](050-service-applications/010-priceprovider/010-public-price-api/020-developer-guide.md) — Architecture, strategies, extensibility

## Shared Platform Documentation (`commercecommons`)

- [Backend Platform Docs Index](../../../commercecommons/docs/backend/README.md) ([GitHub](https://github.com/commerce-stack-solutions/commercecommons/tree/develop/docs/backend))
  - Architecture Overview & ADRs (`docs/backend/010-architecture/`)
  - Development Guides: Data Access, Service, Facade, Controller, CDF, REST API Conventions, Security, SBOM/CVE, Testing, Postman (`docs/backend/020-development/`)
  - Platform Features: Query Filtering, Channels/Countries, RBAC, `$meta`, Service Initialization, Reference Keys, Permission Selectors (`docs/backend/030-features/`)
  - API Reference & Error Codes (`docs/backend/040-api-reference/`)
