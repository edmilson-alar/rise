package mz.rise.core.identity;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.HashMap;
import java.util.Map;

import mz.rise.core.platform.api.security.Role;
import mz.rise.core.support.IntegrationTest;
import mz.rise.core.support.TestAccounts;
import mz.rise.core.support.TestAccounts.Account;
import mz.rise.core.support.TestApi;
import mz.rise.core.support.TestApi.Response;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;

/** Staff sign-in with password and emailed code (ADM-1) and staff management (ADM-2). */
class StaffIT extends IntegrationTest {

    private static final String PASSWORD = "a-long-test-password";

    @Autowired
    JdbcClient jdbc;

    private Response login(String email, String password) {
        return api.post("/api/v1/auth/staff/login", Map.of("email", email, "password", password));
    }

    private Response verify(String challengeId, String code) {
        return api.post("/api/v1/auth/staff/verify", Map.of("challengeId", challengeId, "code", code,
                "device", TestApi.device()));
    }

    /** Invites a staff user as the bootstrap admin, sets the password from the link and signs in. */
    private String signInAs(String email) {
        Response challenge = login(email, PASSWORD);
        assertThat(challenge.status()).as("login of %s", email).isEqualTo(200);
        return verify(challenge.text("challengeId"), accounts.lastCode(email)).text("accessToken");
    }

    private String adminToken() {
        Response challenge = login(ADMIN_EMAIL, ADMIN_PASSWORD);
        assertThat(challenge.status()).isEqualTo(200);
        return verify(challenge.text("challengeId"), accounts.lastCode(ADMIN_EMAIL)).text("accessToken");
    }

    private Response invite(String admin, String email, String role) {
        return api.post("/api/v1/admin/staff", Map.of("email", email, "firstName", "Eva", "lastName", "Silva",
                "role", role), admin);
    }

    private String invitedWithPassword(String admin, String role) {
        String email = TestAccounts.newEmail();
        assertThat(invite(admin, email, role).status()).isEqualTo(201);
        Response set = api.post("/api/v1/auth/staff/password", Map.of("token", accounts.lastLinkToken(email),
                "password", PASSWORD));
        assertThat(set.status()).isEqualTo(204);
        return email;
    }

    @Test
    void ADM_1_staff_sign_in_needs_the_password_and_an_emailed_code() {
        Response challenge = login(ADMIN_EMAIL, ADMIN_PASSWORD);

        assertThat(challenge.status()).isEqualTo(200);
        assertThat(challenge.text("sentTo")).isEqualTo("a***@rise.test");
        assertThat(challenge.body().path("codeLength").asInt()).isEqualTo(6);
        String code = accounts.lastCode(ADMIN_EMAIL);
        assertThat(code).matches("^\\d{6}$");
        String wrong = code.equals("000000") ? "111111" : "000000";
        assertThat(verify(challenge.text("challengeId"), wrong).code()).isEqualTo("AUTH_CODE_INVALID");

        Response session = verify(challenge.text("challengeId"), code);

        assertThat(session.status()).isEqualTo(200);
        assertThat(session.body().path("user").path("permissions").toString())
                .contains("STAFF_MANAGE", "SETTINGS_CHANGE", "AUDIT_VIEW");
        assertThat(verify(challenge.text("challengeId"), code).code()).isEqualTo("AUTH_CHALLENGE_INVALID");
        assertThat(login(ADMIN_EMAIL, "wrong-password").code()).isEqualTo("AUTH_BAD_CREDENTIALS");
    }

    @Test
    void ADM_1_five_wrong_passwords_lock_the_account_for_15_minutes() {
        String email = invitedWithPassword(adminToken(), "operations-agent");

        for (int i = 0; i < 4; i++) {
            assertThat(login(email, "wrong-password-" + i).code()).isEqualTo("AUTH_BAD_CREDENTIALS");
        }
        Response fifth = login(email, "wrong-password-5");
        Response rightPasswordWhileLocked = login(email, PASSWORD);

        assertThat(fifth.status()).isEqualTo(423);
        assertThat(fifth.code()).isEqualTo("AUTH_ACCOUNT_LOCKED");
        assertThat(fifth.body().path("retryAfterSeconds").asInt()).isEqualTo(900);
        assertThat(rightPasswordWhileLocked.code()).isEqualTo("AUTH_ACCOUNT_LOCKED");
    }

    @Test
    void ADM_1_thirty_minutes_without_activity_signs_staff_out() {
        Account agent = accounts.withRole(Role.OPERATIONS_AGENT);
        jdbc.sql("UPDATE identity.session SET last_activity_at = now() - interval '31 minutes' WHERE id = :id")
                .param("id", agent.tokens().sessionId()).update();

        Response refused = api.post("/api/v1/auth/refresh", Map.of("refreshToken", agent.tokens().refreshToken()));

        assertThat(refused.status()).isEqualTo(401);
        assertThat(refused.code()).isEqualTo("AUTH_REFRESH_INVALID");
        assertThat(api.get("/api/v1/me", agent.token()).status()).isEqualTo(401);
    }

    @Test
    void ADM_1_staff_refresh_tokens_last_12_hours() {
        Account agent = accounts.withRole(Role.FINANCE_OFFICER);

        long hours = java.time.Duration.between(java.time.Instant.now(), agent.tokens().refreshExpiresAt()).toHours();

        assertThat(hours).isEqualTo(11);
    }

    @Test
    void ADM_2_platform_admin_invites_changes_role_and_deactivates_staff() {
        String admin = adminToken();
        String email = invitedWithPassword(admin, "operations-agent");
        String staffToken = signInAs(email);
        Response listed = api.get("/api/v1/admin/staff?q=" + email, admin);
        String id = listed.body().path("items").get(0).path("id").asString();
        assertThat(listed.body().path("items").get(0).path("status").asString()).isEqualTo("active");
        long version = listed.body().path("items").get(0).path("version").asLong();

        Response changed = api.patch("/api/v1/admin/staff/" + id, Map.of("role", "finance-officer",
                "version", version, "reason", "Moved to finance"), admin);
        Response stale = api.patch("/api/v1/admin/staff/" + id, Map.of("active", false, "version", version,
                "reason", "Left the company"), admin);
        Response deactivated = api.patch("/api/v1/admin/staff/" + id, Map.of("active", false,
                "version", changed.body().path("version").asLong(), "reason", "Left the company"), admin);

        assertThat(changed.status()).isEqualTo(200);
        assertThat(changed.text("role")).isEqualTo("finance-officer");
        assertThat(stale.code()).isEqualTo("CONFLICT_VERSION");
        assertThat(deactivated.text("status")).isEqualTo("deactivated");
        assertThat(api.get("/api/v1/me", staffToken).status()).isEqualTo(401);
        assertThat(login(email, PASSWORD).code()).isEqualTo("AUTH_USER_BLOCKED");

        Response audit = api.get("/api/v1/admin/audit?recordType=staff&recordId=" + id, admin);
        assertThat(audit.body().path("total").asLong()).isEqualTo(3);
        var roleChange = audit.body().path("items").get(1);
        assertThat(roleChange.path("action").asString()).isEqualTo("staff.role-changed");
        assertThat(roleChange.path("before").path("role").asString()).isEqualTo("operations-agent");
        assertThat(roleChange.path("after").path("role").asString()).isEqualTo("finance-officer");
        assertThat(roleChange.path("reason").asString()).isEqualTo("Moved to finance");
        assertThat(roleChange.path("actorName").asString()).isEqualTo("Admin");
        assertThat(roleChange.path("at").asString()).isNotBlank();
    }

    @Test
    void ADM_2_nobody_changes_their_own_role_or_deactivates_themselves() {
        String admin = adminToken();
        String id = api.get("/api/v1/me", admin).text("id");
        long version = api.get("/api/v1/admin/staff/" + id, admin).body().path("version").asLong();

        Response own = api.patch("/api/v1/admin/staff/" + id, Map.of("role", "operations-agent",
                "version", version, "reason", "Testing"), admin);
        Response self = api.patch("/api/v1/admin/staff/" + id, Map.of("active", false,
                "version", version, "reason", "Testing"), admin);

        assertThat(own.status()).isEqualTo(403);
        assertThat(own.code()).isEqualTo("STAFF_SELF_CHANGE");
        assertThat(self.code()).isEqualTo("STAFF_SELF_CHANGE");
    }

    @Test
    void ADM_2_an_email_can_be_invited_only_once() {
        String admin = adminToken();
        String email = TestAccounts.newEmail();
        invite(admin, email, "finance-officer");

        Response again = invite(admin, email, "operations-agent");

        assertThat(again.status()).isEqualTo(409);
        assertThat(again.code()).isEqualTo("STAFF_EMAIL_TAKEN");
    }

    @Test
    void invitation_links_are_single_use_and_passwords_need_12_characters() {
        String admin = adminToken();
        String email = TestAccounts.newEmail();
        invite(admin, email, "operations-agent");
        String token = accounts.lastLinkToken(email);
        assertThat(api.get("/api/v1/admin/staff?q=" + email, admin).body().path("items").get(0).path("status")
                .asString()).isEqualTo("invited");

        Response weak = api.post("/api/v1/auth/staff/password", Map.of("token", token, "password", "short"));
        Response set = api.post("/api/v1/auth/staff/password", Map.of("token", token, "password", PASSWORD));
        Response reused = api.post("/api/v1/auth/staff/password", Map.of("token", token, "password", PASSWORD));

        assertThat(weak.code()).isEqualTo("AUTH_PASSWORD_WEAK");
        assertThat(set.status()).isEqualTo(204);
        assertThat(reused.code()).isEqualTo("AUTH_LINK_INVALID");
    }

    @Test
    void password_reset_always_answers_202_and_setting_a_password_ends_sessions() {
        String admin = adminToken();
        String email = invitedWithPassword(admin, "finance-officer");
        String staffToken = signInAs(email);

        Response unknown = api.post("/api/v1/auth/staff/password-reset", Map.of("email", "nobody@example.test"));
        Response known = api.post("/api/v1/auth/staff/password-reset", Map.of("email", email));
        Map<String, Object> body = new HashMap<>();
        body.put("token", accounts.lastLinkToken(email));
        body.put("password", "another-long-password");
        Response set = api.post("/api/v1/auth/staff/password", body);

        assertThat(unknown.status()).isEqualTo(202);
        assertThat(known.status()).isEqualTo(202);
        assertThat(set.status()).isEqualTo(204);
        assertThat(api.get("/api/v1/me", staffToken).status()).isEqualTo(401);
        assertThat(login(email, "another-long-password").status()).isEqualTo(200);
    }
}
