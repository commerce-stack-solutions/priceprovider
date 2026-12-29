package io.commercestacksolutions.priceproviderservice.config;

import io.commercestacksolutions.corebusinessentities.dataaccess.language.LanguageEntityRepository;
import io.commercestacksolutions.coreserviceapp.dataaccess.approle.AppRoleEntityRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.TestPropertySource;

import static org.assertj.core.api.Assertions.assertThat;

/**
 * Verifies that the {@code dev} profile starts cleanly on H2 in-memory with
 * Flyway disabled and Hibernate {@code ddl-auto: update} (ADR-004).
 */
@SpringBootTest
@ActiveProfiles("dev")
@TestPropertySource(properties = {
        "spring.datasource.url=jdbc:h2:mem:pps-dev-profile-test;MODE=PostgreSQL;DATABASE_TO_LOWER=TRUE;DB_CLOSE_DELAY=-1",
        "service-config.initialize.essential-data-on=false",
        "service-config.initialize.sample-data-on=false"
})
class DevProfileStartupTest {

    @Autowired
    private AppRoleEntityRepository roleRepository;

    @Autowired
    private LanguageEntityRepository languageRepository;

    @Test
    void devProfileStartsCleanlyWithoutFlywayAndBootstrapsMinimalAdminAccess() {
        assertThat(roleRepository.findByName("priceprovider.admin:Admin")).isPresent();
        assertThat(languageRepository.count()).isGreaterThanOrEqualTo(0);
    }
}
