# Price Provider Service

This project is a Java/Spring Boot backend that provides a RESTful API for managing and retrieving price information. It serves as the backend for the Price Provider application.

## Development and Architecture

For detailed information on the project's architecture, development guidelines, and conventions, please see the [AGENTS.md](AGENTS.md) file.

## Developer Setup

### Prerequisites

*   **Open JDK 25**
*   **IntelliJ IDEA** (or another IDE with Gradle support)

### Building and Running (local developer)

1.  **Clean and Build the project:**
    ```bash
    ./gradlew clean build
    ```

2.  **Run the service locally (H2 in-memory via `dev` profile):**
    ```bash
    ./gradlew bootRun --args='--spring.profiles.active=dev'
    ```

### Environment Configuration

For local development, you can configure environment variables using a `.env` file:

1.  **Copy the example file:**
    ```bash
    cp .env.example .env
    ```

2.  **Edit `.env` to customize your local settings** (e.g., database configuration)

3.  **Using with IntelliJ IDEA:**
    - Install the [EnvFile plugin](https://plugins.jetbrains.com/plugin/7861-envfile)
    - In your Run Configuration, enable the EnvFile plugin and select the `.env` file
    - Now you can run or debug the application with the environment variables loaded

4.  **Using with Gradle bootRun:**
    ```bash
    # Source the .env file before running
    set -a && source .env && set +a && ./gradlew bootRun
    ```

**Note:** The `.env` file is ignored by git to prevent committing sensitive credentials. Use `.env.example` as a template.

### Getting Started with Development (IntelliJ)

The `.run/` directory at the project root contains shared IntelliJ IDEA run configurations that are picked up automatically.

#### Available Run Configurations

**PriceProviderService (dev)**

Runs the service with the `dev` Spring profile using the default H2 in-memory database. No additional setup required.

- Swagger UI: `http://localhost:8080/swagger-ui.html`
- OpenAPI docs: `http://localhost:8080/v3/api-docs`
- H2 Console: `http://localhost:8080/h2-console`
- SQL and DEBUG logging enabled
- Sample data initialization enabled

**PriceProviderService (dev, postgres)**

Runs the service with the `dev` Spring profile connected to the PostgreSQL database started via Docker Compose.

**Prerequisites**: start the database first:
```bash
docker-compose up -d db
```

The following environment variables are injected automatically (these are the default development credentials matching the Docker Compose defaults):

| Variable | Value |
|---|---|
| `PPS_DB_JDBCURL` | `jdbc:postgresql://localhost:5432/priceProviderService` |
| `PPS_DB_USERNAME` | `postgres` |
| `PPS_DB_PASSWORD` | `postgres` |
| `PPS_DB_DRIVER` | `org.postgresql.Driver` |
| `PPS_JPA_DB_PLATFORM` | `org.hibernate.dialect.PostgreSQLDialect` |

> **Note:** The credentials above match the Docker Compose defaults for local development only. Do not use them in any non-local environment.

Features are the same as the `dev` configuration except the H2 console is not available.

### Testing

To run the unit tests for the service, execute the following command:

```bash
./gradlew test
```

## API Testing with Postman

The repository includes a comprehensive Postman collection for testing all API endpoints.

### Postman Collection Location

The Postman collection is located at:
```
postman/pps-postmancollection.json
```

### Importing the Collection

1. **Open Postman** (download from [postman.com](https://www.postman.com/) if needed)
2. Click **Import** in the top left
3. Select **File** and choose `postman/pps-postmancollection.json`
4. The collection will be imported with all endpoints pre-configured

### Available Endpoints in Collection

The collection includes:

**Health Check:**
- Health endpoint for service monitoring

**Units:**
- Get all units (with pagination and sorting)
- Get unit by symbol
- Create new unit (POST /api/units/create)
- Create or update unit (PUT /api/units/{symbol})
- Patch unit (PATCH with RFC 6902 JSON Patch)
- Examples for localized name management

**Price Rows:**
- Get all price rows (with pagination and sorting)
- Get price row by ID
- Create new price row (POST /api/pricerows/create)
- Update price row (PUT /api/pricerows/{id})
- Patch price row (PATCH with RFC 6902 JSON Patch)
- Examples for updating prices, units, and dates

### Configuration

The collection uses a `{{baseUrl}}` variable set to `http://localhost:8080` by default. You can modify this in Postman:

1. Click on the collection name
2. Go to **Variables** tab
3. Update the `baseUrl` value as needed

### Important Notes

- **PUT vs PATCH**: 
  - `PUT` performs a full replacement of the resource (recreate operation)
  - `PATCH` performs a partial update using RFC 6902 JSON Patch standard
  - Use PATCH for incremental updates to avoid unintended data loss
- All PATCH requests use `Content-Type: application/json-patch+json`
- The collection includes examples for both simple and complex operations

### Building Individual Docker Images

To build the backend service and frontend application Docker images separately:

1. **Build the Price Provider Service (Backend):**

   **Linux/macOS:**
   ```bash
   cd services/applications/priceprovider
   ./dockerimage-create.sh [version]
   ```

   **Windows:**
   ```bat
   cd services/applications/priceprovider
   dockerimage-create.bat [version]
   ```

2. **Build the Price Manager App (Frontend):**

   **Linux/macOS:**
   ```bash
   cd app
   ./dockerimage-create.sh [version]
   ```

   **Windows:**
   ```bat
   cd app
   dockerimage-create.bat [version]
   ```

If no version is specified, `0.0.0-SNAPSHOT` will be used as the default.

## Run with Docker Compose (Recommended)

The easiest way to run the entire application stack (database, backend, frontend) is using Docker Compose:

**Linux/macOS:**
```bash
# From the project root directory
./docker-compose-up.sh [version]
```

**Windows:**
```bat
# From the project root directory
docker-compose-up.bat [version]
```

If no version is specified, `0.0.0-SNAPSHOT` will be used as the default.

This will start:
- PostgreSQL database on port 5432
- Backend API on port 8080
- Frontend app on port 80

**Environment Variables:**
You can customize the deployment by setting these environment variables before running docker-compose:

- `PPS_DB_USERNAME` - Database username (default: `postgres`)
- `PPS_DB_PASSWORD` - Database password (default: `postgres`)
- `PPS_DB_JDBCURL` - Database JDBC URL (default: `jdbc:postgresql://db:5432/priceProviderService`)
- `PPS_BASEURL` - Backend API URL for the frontend (default: `http://localhost:8080/`)

**Example:**
```bash
export PPS_DB_PASSWORD=mySecurePassword
export PPS_BASEURL=http://localhost:8080/
./docker-compose-up.sh 1.0.0
```

**To stop all services:**
```bash
./docker-compose-down.sh
```

## Database Configuration

### H2 Database (Local Development via `dev` Profile)

When run locally with the `dev` Spring profile (`./gradlew bootRun --args='--spring.profiles.active=dev'`), the service uses an H2 in-memory database with `ddl-auto: update` and `flyway.enabled: false`. No additional setup is needed.

The H2 console is available at `http://localhost:8080/h2-console` with these credentials:
- JDBC URL: `jdbc:h2:mem:priceProviderService`
- Username: `sa`
- Password: `password`

### PostgreSQL Database (Recommended for Production)

For production deployments, PostgreSQL is recommended. The service automatically detects PostgreSQL when the appropriate environment variables are set:

**Environment Variables:**
- `PPS_DB_JDBCURL` - JDBC URL (e.g., `jdbc:postgresql://localhost:5432/priceProviderService`)
- `PPS_DB_USERNAME` - Database username
- `PPS_DB_PASSWORD` - Database password
- `PPS_DB_DRIVER` - Database driver class (e.g., `org.postgresql.Driver`)
- `PPS_JPA_DB_PLATFORM` - Hibernate dialect (e.g., `org.hibernate.dialect.PostgreSQLDialect`)

The service uses **app-owned SemVer Flyway migrations** (`src/main/resources/db/migration/V1.0.0__initial_schema.sql`; see `commercecommons` [ADR-004](../../../../commercecommons/docs/backend/010-architecture/024-adr004-database-migrations-and-ddl-strategy.md)):
- **Production / Kubernetes (default):** `spring.jpa.hibernate.ddl-auto=none` and `spring.flyway.enabled=false` — migrations run externally via a dedicated Flyway init container / Helm pre-upgrade hook for rolling-update and rollback compatibility.
- **Docker Compose (local demo):** sets `PPS_JPA_DDL_AUTO=update` for fast out-of-the-box demo startup.
- **`dev` profile:** H2 in-memory with `ddl-auto: update` and `flyway.enabled: false`.
- **`test` profile:** H2 (`MODE=PostgreSQL`) with `flyway.enabled: true` and `ddl-auto: validate`, plus `FlywayMigrationAndRollbackTest`.

### Sample Data

The service can be configured to import sample data on startup. This is controlled by the `service-config.initialize.sample-data-on` property in the `src/main/resources/application.yaml` file.

To enable or disable the sample data import, set the property to `true` or `false` respectively:

```yaml
service-config:
  initialize:
    sample-data-on: true # or false
```

## Documentation

For Price Provider-specific backend documentation see [`services/doc/`](../../doc/). Shared platform architecture, development guidelines, features, and API reference live in the sibling `commercecommons` repository ([`docs/backend/`](../../../../commercecommons/docs/backend/)).

### Key Features

- **Query Filtering**: Lucene-like query syntax for flexible data filtering (`q` parameter)
- **Bulk Operations**: Smart field-matching bulk create/update operations for price rows
- **Permission Selectors**: Fine-grained, object-level access control with database-level filtering
  - Field-based permission filters (e.g., `PriceRow[currencyRef=='EUR']:read`)
  - Anonymous and authenticated user support with different permission scopes
  - Database-level filtering for optimal performance
- **Public Price API**: External API for shop systems, PIM, and ERP integration
- **RBAC Security**: Role-based access control with JWT authentication via Keycloak
- **Multi-language Support**: Localized names and translations for all master data

### Quick Links

- [Architecture Overview](../../../../commercecommons/docs/backend/010-architecture/010-overview.md)
- [Development Guide](../../../../commercecommons/docs/backend/020-development/010-development-guide.md)
- [Permission Selectors - Business User Guide](../../../../commercecommons/docs/backend/030-features/090-permissions/010-permission-selectors-user-guide.md)
- [Permission Selectors - Technical Guide](../../../../commercecommons/docs/backend/030-features/090-permissions/020-permission-selectors-developer-guide.md)
- [API Reference](../../../../commercecommons/docs/backend/040-api-reference/010-general-concept.md)
