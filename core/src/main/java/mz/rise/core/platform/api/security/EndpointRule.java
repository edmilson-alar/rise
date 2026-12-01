package mz.rise.core.platform.api.security;

import java.lang.reflect.Method;
import java.util.Optional;

/**
 * The access rule an endpoint declares with {@link PublicEndpoint}, {@link AuthenticatedEndpoint}
 * or {@link RequiresPermission}. Empty when the endpoint declares none or more than one.
 */
public record EndpointRule(Kind kind, Permission permission) {

    public enum Kind { PUBLIC, AUTHENTICATED, PERMISSION }

    public static Optional<EndpointRule> of(Method method) {
        boolean isPublic = method.isAnnotationPresent(PublicEndpoint.class);
        boolean authenticated = method.isAnnotationPresent(AuthenticatedEndpoint.class);
        RequiresPermission requires = method.getAnnotation(RequiresPermission.class);
        int count = (isPublic ? 1 : 0) + (authenticated ? 1 : 0) + (requires != null ? 1 : 0);
        if (count != 1) {
            return Optional.empty();
        }
        if (isPublic) {
            return Optional.of(new EndpointRule(Kind.PUBLIC, null));
        }
        if (authenticated) {
            return Optional.of(new EndpointRule(Kind.AUTHENTICATED, null));
        }
        return Optional.of(new EndpointRule(Kind.PERMISSION, requires.value()));
    }

    /**
     * The audience a path is reserved for: /customer needs a customer (or guest), /merchant a
     * merchant role, /courier a courier and /admin a staff role. Empty for other paths.
     */
    public static Optional<Role.Audience> audienceOf(String path) {
        if (matches(path, "/api/v1/customer")) {
            return Optional.of(Role.Audience.CUSTOMER);
        }
        if (matches(path, "/api/v1/merchant")) {
            return Optional.of(Role.Audience.MERCHANT);
        }
        if (matches(path, "/api/v1/courier")) {
            return Optional.of(Role.Audience.COURIER);
        }
        if (matches(path, "/api/v1/admin")) {
            return Optional.of(Role.Audience.STAFF);
        }
        return Optional.empty();
    }

    /** Whether the caller passes the path guard of the given path. */
    public static boolean audienceAllows(String path, CallerScope caller) {
        return audienceOf(path).map(audience -> caller.hasAudience(audience)
                || (audience == Role.Audience.CUSTOMER && caller.isGuest())).orElse(true);
    }

    private static boolean matches(String path, String prefix) {
        return path.equals(prefix) || path.startsWith(prefix + "/");
    }
}
