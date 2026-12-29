package io.commercestacksolutions.priceproviderservice.config.security;

import io.commercestacksolutions.coreserviceapp.config.security.CoreOidcProperties;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

/**
 * Price Provider OIDC claim-mapping properties bound under
 * {@code priceprovider.oidc}, extending {@link CoreOidcProperties}
 * from {@code :coreserviceapp}.
 */
@Component
@ConfigurationProperties(prefix = "priceprovider.oidc")
public class OidcProperties extends CoreOidcProperties {

    public OidcProperties() {
        super("priceprovider-service");
    }
}
