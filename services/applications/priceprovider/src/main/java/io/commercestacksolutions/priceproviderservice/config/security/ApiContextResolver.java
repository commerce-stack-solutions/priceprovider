package io.commercestacksolutions.priceproviderservice.config.security;

import io.commercestacksolutions.coreserviceapp.config.security.AbstractApiContextResolver;
import org.springframework.stereotype.Component;

/**
 * Resolves the API context (admin vs public) for Price Provider Service
 * by extending {@link AbstractApiContextResolver} from {@code :coreserviceapp}.
 */
@Component
public class ApiContextResolver extends AbstractApiContextResolver {

    public static final String ADMIN_PREFIX = "priceprovider.admin";
    public static final String PUBLIC_PREFIX = "priceprovider.public";

    @Override
    protected String getAdminPermissionPrefix() {
        return ADMIN_PREFIX;
    }

    @Override
    protected String getPublicPermissionPrefix() {
        return PUBLIC_PREFIX;
    }
}
