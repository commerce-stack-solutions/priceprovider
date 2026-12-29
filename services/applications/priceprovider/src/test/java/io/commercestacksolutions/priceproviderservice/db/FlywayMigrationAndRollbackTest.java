package io.commercestacksolutions.priceproviderservice.db;

import org.flywaydb.core.Flyway;
import org.flywaydb.core.api.MigrationInfo;
import org.flywaydb.core.api.MigrationVersion;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.springframework.core.io.ClassPathResource;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.jdbc.datasource.init.ScriptUtils;

import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.util.Arrays;
import java.util.Comparator;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

/**
 * Verifies Flyway migrations and ADR-004 post-1.0.0 rollback compliance:
 * <ul>
 *   <li>All shipped migrations under {@code classpath:db/migration} apply cleanly.</li>
 *   <li>Every migration with SemVer {@code > 1.0.0} MUST have a paired rollback script
 *       under {@code classpath:db/rollback/<script>.rollback.sql} and MUST pass a full
 *       {@code Up → Down → Up} cycle without errors.</li>
 * </ul>
 */
class FlywayMigrationAndRollbackTest {

    private static final MigrationVersion BASELINE_VERSION = MigrationVersion.fromVersion("1.0.0");

    @Test
    void allMigrationsApplyCleanlyAndPost100MigrationsPassUpDownUp() throws Exception {
        String jdbcUrl = freshH2Url();
        Flyway discovery = Flyway.configure()
                .dataSource(jdbcUrl, "sa", "")
                .locations("classpath:db/migration")
                .load();

        List<MigrationInfo> versioned = Arrays.stream(discovery.info().all())
                .filter(info -> info.getVersion() != null)
                .sorted(Comparator.comparing(MigrationInfo::getVersion))
                .toList();

        assertThat(versioned)
                .as("At least the V1.0.0 initial schema baseline must exist")
                .isNotEmpty();
        assertThat(versioned.getFirst().getVersion())
                .isEqualTo(BASELINE_VERSION);

        // Migrate up to 1.0.0 baseline
        Flyway baselineFlyway = Flyway.configure()
                .dataSource(jdbcUrl, "sa", "")
                .locations("classpath:db/migration")
                .target(BASELINE_VERSION)
                .load();
        baselineFlyway.migrate();
        baselineFlyway.validate();

        // For every post-1.0.0 migration, enforce paired rollback script + Up -> Down -> Up
        for (MigrationInfo info : versioned) {
            if (info.getVersion().compareTo(BASELINE_VERSION) <= 0) {
                continue;
            }
            String scriptName = info.getScript();
            String rollbackName = scriptName.replaceFirst("\\.sql$", ".rollback.sql");
            ClassPathResource rollbackResource = new ClassPathResource("db/rollback/" + rollbackName);
            assertThat(rollbackResource.exists())
                    .as("Post-1.0.0 migration %s must have paired rollback script db/rollback/%s (ADR-004)",
                            scriptName, rollbackName)
                    .isTrue();

            verifyUpDownUp(jdbcUrl, new String[]{"classpath:db/migration"}, info.getVersion(), rollbackResource);
        }
    }

    @Test
    void rollbackHarnessVerifiesUpDownUpCycleWithSyntheticPost100Migration(@TempDir Path tempDir) throws Exception {
        Path migrationDir = tempDir.resolve("migration");
        Files.createDirectories(migrationDir);

        Path upSql = migrationDir.resolve("V1.1.0__add_synthetic_rollback_test_col.sql");
        Files.writeString(upSql, "alter table price_row_entity add column synthetic_test_col varchar(64);\n");

        Path downSql = tempDir.resolve("V1.1.0__add_synthetic_rollback_test_col.rollback.sql");
        Files.writeString(downSql, "alter table price_row_entity drop column synthetic_test_col;\n");

        String jdbcUrl = freshH2Url();
        String[] locations = {"classpath:db/migration", "filesystem:" + migrationDir.toAbsolutePath()};

        Flyway baseline = Flyway.configure()
                .dataSource(jdbcUrl, "sa", "")
                .locations(locations)
                .target(BASELINE_VERSION)
                .load();
        baseline.migrate();

        verifyUpDownUp(
                jdbcUrl,
                locations,
                MigrationVersion.fromVersion("1.1.0"),
                new FileSystemResource(downSql));
    }

    private void verifyUpDownUp(
            String jdbcUrl,
            String[] locations,
            MigrationVersion targetVersion,
            Resource rollbackScript) throws Exception {

        // 1. Up
        Flyway up = Flyway.configure()
                .dataSource(jdbcUrl, "sa", "")
                .locations(locations)
                .target(targetVersion)
                .load();
        up.migrate();
        up.validate();

        // 2. Down (verify rollback script has executable SQL, run it, and remove flyway_schema_history row)
        String rollbackSql = rollbackScript.getContentAsString(java.nio.charset.StandardCharsets.UTF_8);
        String executableSql = rollbackSql
                .replaceAll("(?s)/\\*.*?\\*/", "")
                .replaceAll("(?m)--.*$", "")
                .trim();
        assertThat(executableSql)
                .as("Rollback script %s for version %s must contain at least one executable SQL statement",
                        rollbackScript.getFilename(), targetVersion.getVersion())
                .isNotEmpty();

        try (Connection conn = DriverManager.getConnection(jdbcUrl, "sa", "")) {
            ScriptUtils.executeSqlScript(conn, rollbackScript);
            try (PreparedStatement ps = conn.prepareStatement(
                    "delete from \"flyway_schema_history\" where \"version\" = ?")) {
                ps.setString(1, targetVersion.getVersion());
                int deleted = ps.executeUpdate();
                assertThat(deleted)
                        .as("Expected flyway_schema_history row for version %s", targetVersion.getVersion())
                        .isEqualTo(1);
            }
        }

        // 3. Re-Up
        Flyway reUp = Flyway.configure()
                .dataSource(jdbcUrl, "sa", "")
                .locations(locations)
                .target(targetVersion)
                .load();
        reUp.migrate();
        reUp.validate();
    }

    private static String freshH2Url() {
        return "jdbc:h2:mem:pps-flyway-" + UUID.randomUUID()
                + ";MODE=PostgreSQL;DATABASE_TO_LOWER=TRUE;DB_CLOSE_DELAY=-1";
    }
}
