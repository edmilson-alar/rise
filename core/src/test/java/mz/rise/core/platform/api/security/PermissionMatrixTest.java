package mz.rise.core.platform.api.security;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.Arrays;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

import mz.rise.core.platform.api.security.CallerScope.Grant;

import org.junit.jupiter.api.Test;

class PermissionMatrixTest {

    private static Set<Role> allowed(Permission permission) {
        return Arrays.stream(Role.values()).filter(permission::allows).collect(Collectors.toSet());
    }

    @Test
    void ADM_2_only_the_platform_admin_manages_staff_and_settings() {
        assertThat(allowed(Permission.STAFF_MANAGE)).containsExactly(Role.PLATFORM_ADMIN);
        assertThat(allowed(Permission.SETTINGS_CHANGE)).containsExactly(Role.PLATFORM_ADMIN);
    }

    @Test
    void ADM_3_finance_officer_and_platform_admin_view_the_audit_log() {
        assertThat(allowed(Permission.AUDIT_VIEW))
                .containsExactlyInAnyOrder(Role.FINANCE_OFFICER, Role.PLATFORM_ADMIN);
    }

    @Test
    void BR_5_scopes_follow_the_matrix() {
        assertThat(Permission.ORDER_VIEW.scopeFor(Role.MERCHANT_OWNER)).isEqualTo(Scope.MERCHANT);
        assertThat(Permission.ORDER_VIEW.scopeFor(Role.STORE_STAFF)).isEqualTo(Scope.STORES);
        assertThat(Permission.ORDER_REFUND.scopeFor(Role.OPERATIONS_AGENT)).isEqualTo(Scope.LIMIT);
        assertThat(Permission.CART_MANAGE.scopeFor(Role.GUEST)).isEqualTo(Scope.OWN);
        assertThat(Permission.CHECKOUT.scopeFor(Role.GUEST)).isEqualTo(Scope.NONE);
    }

    @Test
    void BR_5_records_outside_the_scope_are_not_reached() {
        UUID merchant = UUID.randomUUID();
        UUID store = UUID.randomUUID();
        CallerScope staff = new CallerScope(UUID.randomUUID(), null, "merchant", "Ana",
                List.of(new Grant(Role.STORE_STAFF, merchant, Set.of(store))));
        CallerScope owner = new CallerScope(UUID.randomUUID(), null, "merchant", "Rui",
                List.of(new Grant(Role.MERCHANT_OWNER, merchant, Set.of())));

        assertThat(staff.canReach(Permission.ORDER_VIEW, null, merchant, store)).isTrue();
        assertThat(staff.canReach(Permission.ORDER_VIEW, null, merchant, UUID.randomUUID())).isFalse();
        assertThat(owner.canReach(Permission.ORDER_VIEW, null, merchant, UUID.randomUUID())).isTrue();
        assertThat(owner.canReach(Permission.ORDER_VIEW, null, UUID.randomUUID(), null)).isFalse();
    }

    @Test
    void a_caller_with_several_roles_gets_the_widest_scope() {
        CallerScope both = new CallerScope(UUID.randomUUID(), null, "admin", "Eva",
                List.of(Grant.of(Role.CUSTOMER), Grant.of(Role.OPERATIONS_AGENT)));

        assertThat(both.scopeFor(Permission.ORDER_VIEW)).isEqualTo(Scope.ALL);
        assertThat(both.permissionCodes()).contains("CHECKOUT", "COURIER_ASSIGN").doesNotContain("STAFF_MANAGE");
    }

    @Test
    void path_guards_reserve_paths_for_their_audience() {
        CallerScope customer = new CallerScope(UUID.randomUUID(), null, "customer", "C",
                List.of(Grant.of(Role.CUSTOMER)));

        assertThat(EndpointRule.audienceAllows("/api/v1/customer/carts", customer)).isTrue();
        assertThat(EndpointRule.audienceAllows("/api/v1/admin/staff", customer)).isFalse();
        assertThat(EndpointRule.audienceAllows("/api/v1/merchant/orders", customer)).isFalse();
        assertThat(EndpointRule.audienceAllows("/api/v1/me", customer)).isTrue();
        assertThat(EndpointRule.audienceAllows("/api/v1/customer/carts", CallerScope.guest(UUID.randomUUID())))
                .isTrue();
    }
}
