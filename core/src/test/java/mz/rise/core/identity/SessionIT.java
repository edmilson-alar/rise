package mz.rise.core.identity;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.Map;

import mz.rise.core.identity.api.GuestSignedIn;
import mz.rise.core.platform.api.security.Role;
import mz.rise.core.support.IntegrationTest;
import mz.rise.core.support.TestAccounts;
import mz.rise.core.support.TestAccounts.Account;
import mz.rise.core.support.TestApi;
import mz.rise.core.support.TestApi.Response;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;

/** Access and refresh tokens, sign-out, GET /me and guest sessions (S2-03, S2-08, S2-09). */
class SessionIT extends IntegrationTest {

    @Autowired
    JdbcClient jdbc;

    private Response refresh(String refreshToken) {
        return api.post("/api/v1/auth/refresh", Map.of("refreshToken", refreshToken));
    }

    @Test
    void refresh_tokens_rotate_on_every_use() {
        Account customer = accounts.withRole(Role.CUSTOMER);

        Response first = refresh(customer.tokens().refreshToken());
        Response second = refresh(first.text("refreshToken"));

        assertThat(first.status()).isEqualTo(200);
        assertThat(first.text("refreshToken")).isNotEqualTo(customer.tokens().refreshToken());
        assertThat(second.status()).isEqualTo(200);
        assertThat(api.get("/api/v1/me", second.text("accessToken")).status()).isEqualTo(200);
        String stored = jdbc.sql("SELECT refresh_token_hash FROM identity.session WHERE id = :id")
                .param("id", customer.tokens().sessionId()).query(String.class).single();
        assertThat(stored).isNotEqualTo(second.text("refreshToken")).hasSize(64);
    }

    @Test
    void reusing_a_refresh_token_revokes_the_whole_session() {
        Account customer = accounts.withRole(Role.CUSTOMER);
        Response rotated = refresh(customer.tokens().refreshToken());

        Response reused = refresh(customer.tokens().refreshToken());
        Response newestAfterReuse = refresh(rotated.text("refreshToken"));

        assertThat(reused.status()).isEqualTo(401);
        assertThat(reused.code()).isEqualTo("AUTH_REFRESH_REUSED");
        assertThat(newestAfterReuse.code()).isEqualTo("AUTH_REFRESH_INVALID");
        assertThat(api.get("/api/v1/me", rotated.text("accessToken")).status()).isEqualTo(401);
    }

    @Test
    void logout_ends_the_session_of_the_access_token() {
        Account courier = accounts.withRole(Role.COURIER);

        Response out = api.post("/api/v1/auth/logout", null, courier.token());

        assertThat(out.status()).isEqualTo(204);
        assertThat(api.get("/api/v1/me", courier.token()).code()).isEqualTo("AUTH_REQUIRED");
        assertThat(refresh(courier.tokens().refreshToken()).code()).isEqualTo("AUTH_REFRESH_INVALID");
    }

    @Test
    void ADM_2_blocked_user_loses_access_even_with_an_unexpired_access_token() {
        Account customer = accounts.withRole(Role.CUSTOMER);
        assertThat(api.get("/api/v1/me", customer.token()).status()).isEqualTo(200);
        jdbc.sql("UPDATE identity.app_user SET status = 'blocked' WHERE id = :id").param("id", customer.id()).update();

        // the session check is cached for at most 30 s; the test clears the cache instead of waiting
        accounts.resetCaches();

        assertThat(api.get("/api/v1/me", customer.token()).status()).isEqualTo(401);
        assertThat(refresh(customer.tokens().refreshToken()).code()).isEqualTo("AUTH_USER_BLOCKED");
    }

    @Test
    void missing_and_invalid_tokens_are_auth_required() {
        assertThat(api.get("/api/v1/me", null).code()).isEqualTo("AUTH_REQUIRED");
        Response invalid = api.get("/api/v1/me", "not-a-token");
        assertThat(invalid.status()).isEqualTo(401);
        assertThat(invalid.code()).isEqualTo("AUTH_REQUIRED");
    }

    @Test
    void me_shows_roles_with_scope_and_permissions() {
        Account manager = accounts.withRole(Role.STORE_MANAGER);

        Response me = api.get("/api/v1/me", manager.token());

        assertThat(me.status()).isEqualTo(200);
        var role = me.body().path("roles").get(0);
        assertThat(role.path("role").asString()).isEqualTo("store-manager");
        assertThat(role.path("merchantId").asString()).isEqualTo(TestAccounts.MERCHANT.toString());
        assertThat(role.path("storeIds").get(0).asString()).isEqualTo(TestAccounts.STORE.toString());
        assertThat(me.body().path("permissions").toString()).contains("CATALOG_EDIT").doesNotContain("STAFF_MANAGE");
    }

    @Test
    void CUS_2_guest_sign_in_publishes_guest_signed_in_for_carts_and_addresses() {
        Response guest = api.post("/api/v1/auth/guest", Map.of("device", TestApi.device()));
        String phone = TestAccounts.newPhone();
        api.post("/api/v1/auth/code/request", TestAccounts.codeRequest(phone, "customer"));
        Map<String, Object> verify = new java.util.HashMap<>(TestAccounts.codeVerify(phone, accounts.lastCode(phone),
                "customer"));
        verify.put("guestToken", guest.text("guestToken"));

        Response session = api.post("/api/v1/auth/code/verify", verify);

        assertThat(guest.status()).isEqualTo(200);
        assertThat(session.status()).isEqualTo(200);
        assertThat(events.guestSignIns()).filteredOn(e -> e.guestId().toString().equals(guest.text("guestId")))
                .singleElement().satisfies(e -> {
            assertThat(e.guestId().toString()).isEqualTo(guest.text("guestId"));
            assertThat(e.userId().toString()).isEqualTo(session.body().path("user").path("id").asString());
        });
    }

    @Test
    void guests_are_not_signed_in_users() {
        String guest = accounts.guestToken();

        assertThat(api.get("/api/v1/me", guest).status()).isEqualTo(403);
    }
}
