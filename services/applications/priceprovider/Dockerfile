# Stage 1: Build stage
# Use a JDK image to build the application
FROM eclipse-temurin:25-jdk-noble AS builder

# Install the CA bundle and curl so Gradle can download dependencies from HTTPS
# endpoints in the minimal container image. The Temurin JDK base image does not
# automatically populate the Java trust store from the OS bundle, so import the
# system CA file explicitly before Gradle runs.
RUN apt-get update && \
    apt-get install -y --no-install-recommends curl ca-certificates ca-certificates-java && \
    keytool -importcert -noprompt -storepass changeit -keystore "$JAVA_HOME/lib/security/cacerts" -alias ca-certificates -file /etc/ssl/certs/ca-certificates.crt && \
    update-ca-certificates -f && \
    rm -rf /var/lib/apt/lists/*

# Set the working directory in the container (parent workspace containing commercecommons/ and priceprovider/)
WORKDIR /workspace

# Copy the platform modules from sibling commercecommons
COPY commercecommons/services/platform/cdf-plugin commercecommons/services/platform/cdf-plugin
COPY commercecommons/services/platform/commons commercecommons/services/platform/commons
COPY commercecommons/services/platform/corebusinessentities commercecommons/services/platform/corebusinessentities
COPY commercecommons/services/platform/coreserviceapp commercecommons/services/platform/coreserviceapp

# Copy the priceprovider application files
COPY priceprovider/services/applications/priceprovider priceprovider/services/applications/priceprovider

# Grant execution rights and ensure LF line endings for the priceprovider gradlew
RUN sed -i 's/\r$//' ./priceprovider/services/applications/priceprovider/gradlew && chmod +x ./priceprovider/services/applications/priceprovider/gradlew

# Build the application from the priceprovider root directory
WORKDIR /workspace/priceprovider/services/applications/priceprovider
RUN ./gradlew bootJar --no-daemon

# Stage 2: Runtime stage
# Use a JRE image for a smaller final image size
FROM eclipse-temurin:25-jre-noble

# Install curl for the Docker health check
RUN apt-get update && apt-get install -y --no-install-recommends curl && rm -rf /var/lib/apt/lists/*

# Set the working directory for the application
WORKDIR /app

# The application requires the 'initialize' data directory to be present.
# It is located in the priceprovider application module.
COPY priceprovider/services/applications/priceprovider/src/main/resources/initialize /app/initialize/

# Set the environment variable to inform the application where to find the data files.
ENV SERVICE_CONFIG_INITIALIZE_DATA_FOLDER=/app/initialize/

# Copy the built JAR from the builder stage to the final image
COPY --from=builder /workspace/priceprovider/services/applications/priceprovider/build/libs/*.jar app.jar

# Expose the port on which the application will run
EXPOSE 8080

# Define the command to run the application when the container starts
ENTRYPOINT ["java", "-jar", "app.jar"]
