package mz.rise.core.identity;

import static mz.rise.core.support.TestAccounts.codeRequest;
import static mz.rise.core.support.TestAccounts.codeVerify;
import static org.assertj.core.api.Assertions.assertThat;

import java.util.Map;

import mz.rise.core.identity.internal.SignInTarget;
import mz.rise.core.identity.internal.code.CodeLimiter;
import mz.rise.core.support.IntegrationTest;
import mz.rise.core.support.TestAccounts;
import mz.rise.core.support.TestApi.Response;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.jdbc.core.simple.JdbcClient;

/** Phone and email sign-in with one-time codes (CUS-1, COU-2, BR-1, BR-2, BR-4, merchant users). */
class CodeSignInIT extends IntegrationTest {

    @Autowired
    StringRedisTemplate redis;

    @Autowired
    JdbcClient jdbc;

    private Response request(String target, String app) {
        return api.post("/api/v1/auth/code/request", codeRequest(target, app));
    }

    private Response verify(String target, String code, String app) {
        return api.post("/api/v1/auth/code/verify", codeVerify(target, code, app));
    }

    private void allowNextRequestNow(String target) {
        redis.delete("otp:resend:" + CodeLimiter.key(SignInTarget.parse(target)));
    }

    @Test
    void CUS_1_valid_number_gets_a_4_digit_code_by_whatsapp() {
        String phone = TestAccounts.newPhone();

        Response sent = request(phone.substring(4), "customer");

        assertThat(sent.status()).isEqualTo(202);
        assertThat(sent.text("target")).isEqualTo(phone);
        assertThat(sent.text("channel")).isEqualTo("whatsapp");
        assertThat(sent.body().path("codeLength").asInt()).isEqualTo(4);
        assertThat(sent.body().path("expiresInSeconds").asInt()).isEqualTo(300);
        assertThat(sent.body().path("resendAfterSeconds").asInt()).isEqualTo(30);
        assertThat(accounts.lastCode(phone)).matches("^\\d{4}$");
        String stored = jdbc.sql("SELECT code_hash FROM identity.one_time_code WHERE target = :t")
                .param("t", phone).query(String.class).single();
        assertThat(stored).isNotEqualTo(accounts.lastCode(phone)).hasSize(64);
    }

    @Test
    void CUS_1_use_sms_instead_sends_by_sms() {
        String phone = TestAccounts.newPhone();

        Response sent = api.post("/api/v1/auth/code/request", Map.of("target", phone, "app", "customer",
                "channel", "sms"));

        assertThat(sent.text("channel")).isEqualTo("sms");
    }

    @Test
    void CUS_1_invalid_number_is_refused() {
        Response refused = request("821234567", "customer");

        assertThat(refused.status()).isEqualTo(400);
        assertThat(refused.code()).isEqualTo("AUTH_INVALID_PHONE");
        assertThat(refused.headers().get("content-type")).startsWith("application/problem+json");
        assertThat(refused.text("detail")).contains("Número inválido");
    }

    @Test
    void CUS_1_three_wrong_codes_lock_verification_for_5_minutes() {
        String phone = TestAccounts.newPhone();
        request(phone, "customer");
        String wrong = accounts.lastCode(phone).equals("0000") ? "1111" : "0000";

        Response first = verify(phone, wrong, "customer");
        Response second = verify(phone, wrong, "customer");
        Response third = verify(phone, wrong, "customer");
        Response afterLock = verify(phone, accounts.lastCode(phone), "customer");

        assertThat(first.code()).isEqualTo("AUTH_CODE_INVALID");
        assertThat(first.body().path("attemptsLeft").asInt()).isEqualTo(2);
        assertThat(second.body().path("attemptsLeft").asInt()).isEqualTo(1);
        assertThat(third.status()).isEqualTo(423);
        assertThat(third.code()).isEqualTo("AUTH_CODE_LOCKED");
        assertThat(third.body().path("retryAfterSeconds").asInt()).isEqualTo(300);
        assertThat(afterLock.status()).isEqualTo(423);
        assertThat(afterLock.body().path("retryAfterSeconds").asInt()).isBetween(1, 300);
    }

    @Test
    void BR_2_a_new_code_needs_30_seconds_between_requests() {
        String phone = TestAccounts.newPhone();
        request(phone, "customer");

        Response tooSoon = request(phone, "customer");

        assertThat(tooSoon.status()).isEqualTo(429);
        assertThat(tooSoon.code()).isEqualTo("AUTH_RESEND_TOO_SOON");
        assertThat(tooSoon.body().path("retryAfterSeconds").asInt()).isBetween(1, 30);
        assertThat(tooSoon.headers()).containsKey("retry-after");
    }

    @Test
    void CUS_1_fourth_request_within_15_minutes_is_refused_with_the_wait() {
        String phone = TestAccounts.newPhone();
        for (int i = 0; i < 3; i++) {
            assertThat(request(phone, "customer").status()).isEqualTo(202);
            allowNextRequestNow(phone);
        }

        Response fourth = request(phone, "customer");

        assertThat(fourth.status()).isEqualTo(429);
        assertThat(fourth.code()).isEqualTo("AUTH_TOO_MANY_REQUESTS");
        assertThat(fourth.body().path("retryAfterSeconds").asInt()).isBetween(1, 900);
    }

    @Test
    void CUS_1_new_number_creates_the_account_and_only_the_first_name_is_asked() {
        String phone = TestAccounts.newPhone();
        request(phone, "customer");

        Response session = verify(phone, accounts.lastCode(phone), "customer");

        assertThat(session.status()).isEqualTo(200);
        assertThat(session.body().path("isNewUser").asBoolean()).isTrue();
        assertThat(session.body().path("user").path("profileComplete").asBoolean()).isFalse();
        assertThat(session.body().path("user").path("phone").asString()).isEqualTo(phone);
        assertThat(session.body().path("user").path("roles").get(0).path("role").asString()).isEqualTo("customer");
        String token = session.text("accessToken");

        Response named = api.patch("/api/v1/me", Map.of("firstName", "Ana"), token);

        assertThat(named.status()).isEqualTo(200);
        assertThat(named.body().path("profileComplete").asBoolean()).isTrue();
        assertThat(named.text("firstName")).isEqualTo("Ana");
    }

    @Test
    void CUS_1_email_code_signs_in_as_an_alternative() {
        String email = TestAccounts.newEmail().toUpperCase();
        Response sent = request(email, "customer");
        String normalised = email.toLowerCase();

        Response session = verify(email, accounts.lastCode(normalised), "customer");

        assertThat(sent.text("channel")).isEqualTo("email");
        assertThat(sent.text("target")).isEqualTo(normalised);
        assertThat(session.status()).isEqualTo(200);
        assertThat(session.body().path("user").path("email").asString()).isEqualTo(normalised);
    }

    @Test
    void COU_2_couriers_sign_in_with_phone_and_code() {
        String phone = TestAccounts.newPhone();
        request(phone, "courier");

        Response session = verify(phone, accounts.lastCode(phone), "courier");

        assertThat(session.status()).isEqualTo(200);
        assertThat(session.body().path("user").path("roles").size()).isZero();
    }

    @Test
    void BR_4_blocked_users_cannot_sign_in() {
        String phone = TestAccounts.newPhone();
        request(phone, "customer");
        verify(phone, accounts.lastCode(phone), "customer");
        jdbc.sql("UPDATE identity.app_user SET status = 'blocked' WHERE phone = :p").param("p", phone).update();
        allowNextRequestNow(phone);
        request(phone, "customer");

        Response refused = verify(phone, accounts.lastCode(phone), "customer");

        assertThat(refused.status()).isEqualTo(403);
        assertThat(refused.code()).isEqualTo("AUTH_USER_BLOCKED");
    }

    @Test
    void merchant_app_admits_only_users_with_a_merchant_role() {
        String phone = TestAccounts.newPhone();
        request(phone, "merchant");

        Response refused = verify(phone, accounts.lastCode(phone), "merchant");

        assertThat(refused.status()).isEqualTo(403);
        assertThat(refused.code()).isEqualTo("AUTH_NO_ACCESS");
    }

    @Test
    void staging_seed_merchant_owner_and_store_staff_sign_in_to_the_merchant_app() {
        for (String phone : new String[] {"+258840000001", "+258840000002"}) {
            allowNextRequestNow(phone);
            redis.delete("otp:count:" + CodeLimiter.key(SignInTarget.parse(phone)));
            request(phone, "merchant");

            Response session = verify(phone, accounts.lastCode(phone), "merchant");

            assertThat(session.status()).isEqualTo(200);
            assertThat(session.body().path("user").path("roles").get(0).path("merchantId").asString())
                    .isEqualTo(TestAccounts.MERCHANT.toString());
        }
    }

    @Test
    void messages_follow_accept_language() {
        Response english = api.call("POST", "/api/v1/auth/code/request", codeRequest("12", "customer"), null,
                Map.of("Accept-Language", "en"));

        assertThat(english.text("detail")).startsWith("Invalid number");
    }

    @Test
    void validation_errors_are_validation_failed_with_fields() {
        Response invalid = api.post("/api/v1/auth/code/request", Map.of("target", "841234567"));

        assertThat(invalid.status()).isEqualTo(400);
        assertThat(invalid.code()).isEqualTo("VALIDATION_FAILED");
        assertThat(invalid.body().path("fields").get(0).path("field").asString()).isEqualTo("app");
    }
}
