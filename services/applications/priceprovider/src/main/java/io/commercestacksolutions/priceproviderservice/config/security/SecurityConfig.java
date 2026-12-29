package io.commercestacksolutions.priceproviderservice.config.security;

import io.commercestacksolutions.coreserviceapp.config.security.AbstractSecurityConfig;
import io.commercestacksolutions.coreserviceapp.config.security.BaseJwtClaimsExtractor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.annotation.web.configurers.AuthorizeHttpRequestsConfigurer;
import org.springframework.security.web.SecurityFilterChain;

/**
 * Spring Security JWT resource-server configuration for Price Provider Service,
 * extending {@link AbstractSecurityConfig} from {@code :coreserviceapp}.
 */
@Configuration
@EnableWebSecurity
@EnableMethodSecurity(prePostEnabled = true)
public class SecurityConfig extends AbstractSecurityConfig {

    @Value("${priceprovider.cors.allowed-origins:*}")
    private String[] allowedOrigins;

    public SecurityConfig(BaseJwtClaimsExtractor jwtClaimsExtractor) {
        super(jwtClaimsExtractor);
    }

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        return buildSecurityFilterChain(http);
    }

    @Override
    protected String[] getAllowedOrigins() {
        return allowedOrigins;
    }

    @Override
    protected void configureCustomAuthorizeHttpRequests(
            AuthorizeHttpRequestsConfigurer<HttpSecurity>.AuthorizationManagerRequestMatcherRegistry auth) {
        // Public price API – method-level permissions are enforced via @PreAuthorize
        auth.requestMatchers("/public/api/**").permitAll();
        // Infrastructure / tooling
        auth.requestMatchers("/public/actuator/**").permitAll();
        auth.requestMatchers("/h2-console/**").permitAll();
    }
}
