package mz.rise.core.platform.api.security;

import java.lang.annotation.Documented;
import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

/**
 * The endpoint needs a signed-in caller holding this permission in one of their roles
 * (403 FORBIDDEN otherwise, 401 AUTH_REQUIRED when not signed in). Every endpoint carries
 * exactly one of {@link RequiresPermission}, {@link PublicEndpoint} or
 * {@link AuthenticatedEndpoint}; unmarked endpoints are refused (NFR-1).
 */
@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
@Documented
public @interface RequiresPermission {

    Permission value();
}
