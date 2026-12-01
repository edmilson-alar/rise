package mz.rise.core.platform.api.security;

import java.util.Arrays;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Objects;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

import mz.rise.core.platform.api.ErrorCode;
import mz.rise.core.platform.api.RiseException;

/**
 * Who is calling and how far they reach: user id, roles with their merchant and stores,
 * and the session. Scoped queries take it to filter records (BR-5); a record outside the
 * caller's scope is reported as not found (404), never as forbidden.
 *
 * @param userId      the user (for a guest: the guest id)
 * @param sessionId   the session of the access token (null for guests)
 * @param app         the app the session belongs to (customer, courier, merchant, ...)
 * @param displayName first and last name, for audit entries
 * @param grants      the roles held, with merchant and stores where they apply
 */
public record CallerScope(UUID userId, UUID sessionId, String app, String displayName, List<Grant> grants) {

    public CallerScope {
        Objects.requireNonNull(userId, "userId");
        grants = List.copyOf(grants);
    }

    /** One role held, with the merchant (merchant roles) and stores (store manager and staff). */
    public record Grant(Role role, UUID merchantId, Set<UUID> storeIds) {

        public Grant {
            Objects.requireNonNull(role, "role");
            storeIds = storeIds == null ? Set.of() : Set.copyOf(storeIds);
        }

        public static Grant of(Role role) {
            return new Grant(role, null, Set.of());
        }
    }

    public static CallerScope guest(UUID guestId) {
        return new CallerScope(guestId, null, "customer", "Guest", List.of(Grant.of(Role.GUEST)));
    }

    public Set<Role> roles() {
        return grants.stream().map(Grant::role).collect(Collectors.toCollection(LinkedHashSet::new));
    }

    public boolean hasRole(Role role) {
        return grants.stream().anyMatch(g -> g.role() == role);
    }

    public boolean hasAudience(Role.Audience audience) {
        return grants.stream().anyMatch(g -> g.role().audience() == audience);
    }

    public boolean isGuest() {
        return hasRole(Role.GUEST);
    }

    /** The merchant of the caller's merchant roles, or null. */
    public UUID merchantId() {
        return grants.stream().map(Grant::merchantId).filter(Objects::nonNull).findFirst().orElse(null);
    }

    /** Every store assigned to the caller through store manager or store staff roles. */
    public Set<UUID> storeIds() {
        return grants.stream().flatMap(g -> g.storeIds().stream()).collect(Collectors.toUnmodifiableSet());
    }

    /** The widest scope any of the caller's roles has for the permission. */
    public Scope scopeFor(Permission permission) {
        return grants.stream().map(g -> permission.scopeFor(g.role())).reduce(Scope.NONE, Scope::widest);
    }

    public boolean has(Permission permission) {
        return scopeFor(permission).allowed();
    }

    /** Permission codes the caller holds, as shown in GET /me. */
    public List<String> permissionCodes() {
        return Arrays.stream(Permission.values()).filter(this::has).map(Enum::name).toList();
    }

    /**
     * Whether a record is inside the caller's scope for a permission.
     *
     * @param ownerUserId the user the record belongs to (OWN), may be null
     * @param merchantId  the merchant of the record (MERCHANT), may be null
     * @param storeId     the store of the record (STORES), may be null
     */
    public boolean canReach(Permission permission, UUID ownerUserId, UUID merchantId, UUID storeId) {
        for (Grant grant : grants) {
            boolean reach = switch (permission.scopeFor(grant.role())) {
                case NONE -> false;
                case ALL, LIMIT -> true;
                case OWN -> userId.equals(ownerUserId);
                case MERCHANT -> merchantId != null && merchantId.equals(grant.merchantId());
                case STORES -> storeId != null && grant.storeIds().contains(storeId);
            };
            if (reach) {
                return true;
            }
        }
        return false;
    }

    /** Throws NOT_FOUND when the record is outside the caller's scope (BR-5). */
    public void requireReach(Permission permission, UUID ownerUserId, UUID merchantId, UUID storeId) {
        if (!canReach(permission, ownerUserId, merchantId, storeId)) {
            throw RiseException.of(ErrorCode.NOT_FOUND);
        }
    }
}
