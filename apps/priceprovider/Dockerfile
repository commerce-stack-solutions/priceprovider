# Stage 1: Build stage
# Use a Node.js image to build the shared base libraries (commercecommons) and Angular application
FROM node:26-alpine AS builder

# Build shared base libraries (core, corebusiness) from sibling commercecommons
WORKDIR /workspace/commercecommons/apps-libs
COPY commercecommons/apps-libs/package.json commercecommons/apps-libs/package-lock.json ./
RUN npm ci
COPY commercecommons/apps-libs/ ./
RUN npm run build

# Build the Price Manager Angular application
WORKDIR /workspace/priceprovider/apps/priceprovider
COPY priceprovider/apps/priceprovider/package.json priceprovider/apps/priceprovider/package-lock.json ./
RUN npm ci
COPY priceprovider/apps/priceprovider/ ./
RUN npm run build

# Stage 2: Runtime stage
# Use Apache HTTP Server to serve the static files
FROM httpd:2.4-alpine

# Install required tools
RUN apk add --no-cache bash sed dos2unix

# Copy the built application from the builder stage
COPY --from=builder /workspace/priceprovider/apps/priceprovider/dist/pricemanager-app/browser /usr/local/apache2/htdocs/

# Copy custom Apache configuration
COPY priceprovider/apps/priceprovider/docker/httpd.conf /usr/local/apache2/conf/httpd.conf

# Copy .htaccess file for URL rewriting
COPY priceprovider/apps/priceprovider/docker/.htaccess /usr/local/apache2/htdocs/.htaccess

# Copy the entrypoint script and fix line endings
COPY priceprovider/apps/priceprovider/docker/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN dos2unix /usr/local/bin/entrypoint.sh && \
    chmod +x /usr/local/bin/entrypoint.sh

# ---------------------------------------------------------------------------
# Environment variables (configure at runtime via docker-compose or -e flags)
# ---------------------------------------------------------------------------
# PPS_BASEURL         – Base URL of the Price Provider Service backend that the
#                       Angular application calls for API requests.
#                       (default: http://localhost:8080/)
# PPS_OIDC_ISSUER_URI    – OIDC issuer URI of the Keycloak realm used for
#                         authentication.  The entrypoint script replaces the
#                         production placeholder at container start-up so the app
#                         can reach the correct Keycloak instance without a
#                         rebuild.
#                         (default: https://auth.example.com/realms/priceprovider)
# PPS_OIDC_REQUIRE_HTTPS – Whether the OIDC library enforces HTTPS for the
#                         issuer URI.  Set to "false" when using a plain HTTP
#                         Keycloak endpoint (e.g. local dev with
#                         http://localhost:8081).
#                         (default: true – matches the production build)
# ---------------------------------------------------------------------------

# Set environment variables for runtime replacement (defaults match the values
# compiled into the production build so that a standalone container works
# without any configuration)
ENV PPS_BASEURL=http://localhost:8080/
ENV PPS_OIDC_ISSUER_URI=https://auth.example.com/realms/priceprovider
ENV PPS_OIDC_REQUIRE_HTTPS=true

# Expose port 80
EXPOSE 80

# Use the entrypoint script to replace the API base URL before starting Apache
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
