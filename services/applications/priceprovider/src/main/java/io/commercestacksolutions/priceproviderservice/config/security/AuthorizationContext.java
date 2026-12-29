package io.commercestacksolutions.priceproviderservice.config.security;

import io.commercestacksolutions.coreserviceapp.config.security.BaseAuthorizationContext;
import io.commercestacksolutions.coreserviceapp.config.security.BaseJwtClaimsExtractor;
import io.commercestacksolutions.coreserviceapp.service.approle.AppRoleService;
import org.springframework.context.annotation.Lazy;
import org.springframework.stereotype.Component;

/**
 * Price Provider authorization context extending {@link BaseAuthorizationContext}
 * from {@code :coreserviceapp} to grant {@code priceprovider.public:AnonymousUser}
 * permissions on unauthenticated public API requests.
 */
@Component
public class AuthorizationContext extends BaseAuthorizationContext {

    public static final String ANONYMOUS_USER_ROLE_NAME = "priceprovider.public:AnonymousUser";

    public AuthorizationContext(
            BaseJwtClaimsExtractor jwtClaimsExtractor,
            @Lazy AppRoleService appRoleService) {
        super(jwtClaimsExtractor, appRoleService);
    }

    @Override
    protected String getAnonymousUserRoleName() {
        return ANONYMOUS_USER_ROLE_NAME;
    }
}
