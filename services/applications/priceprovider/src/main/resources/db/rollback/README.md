# Database Migration Rollback Scripts (`db/rollback/`)

This directory holds the paired rollback SQL scripts for every Flyway migration **after** the initial `1.0.0` baseline (see [ADR-004](../../../../../../../../../commercecommons/docs/backend/010-architecture/024-adr004-database-migrations-and-ddl-strategy.md)).

## Rules

1. **Pre-`1.0.0` (current state):** All schema changes are consolidated into `db/migration/V1.0.0__initial_schema.sql`. No rollback script is required for `1.0.0`.
2. **Post-`1.0.0` (mandatory):** For every migration `db/migration/V<major>.<minor>.<patch>__<description>.sql` with version `> 1.0.0`:
   - The forward migration must follow the **Expand / Contract** pattern so version `N-1` stays runnable against the migrated schema during Kubernetes rolling updates and instant app rollbacks (`ddl-auto: none`).
   - Add a matching rollback script here with the exact filename:
     ```text
     V<major>.<minor>.<patch>__<description>.rollback.sql
     ```
   - `FlywayMigrationAndRollbackTest` automatically verifies in CI that every migration `> 1.0.0` has a matching `.rollback.sql` and passes a full **`Up → Down → Up`** cycle.
