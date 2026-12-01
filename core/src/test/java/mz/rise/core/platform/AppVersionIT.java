package mz.rise.core.platform;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.Map;

import mz.rise.core.platform.api.security.Role;
import mz.rise.core.support.IntegrationTest;
import mz.rise.core.support.TestAccounts.Account;
import mz.rise.core.support.TestApi.Response;

import org.junit.jupiter.api.Test;

/** Forced updates through X-App and /public/app-config (S2-08). */
class AppVersionIT extends IntegrationTest {

    @Test
    void apps_older_than_the_minimum_version_must_update() {
        Account admin = accounts.withRole(Role.PLATFORM_ADMIN);
        Account customer = accounts.withRole(Role.CUSTOMER);
        String key = "/api/v1/admin/settings/app.minimum-version.courier";
        long version = api.get("/api/v1/admin/settings", admin.token()).body().valueStream()
                .filter(s -> s.path("key").asString().equals("app.minimum-version.courier"))
                .findFirst().orElseThrow().path("version").asLong();
        assertThat(api.patch(key, Map.of("value", "0.3.0", "reason", "Forced update test", "version", version),
                admin.token()).status()).isEqualTo(200);

        Response old = api.call("GET", "/api/v1/me", null, customer.token(), Map.of("X-App", "courier/0.2.9"));
        Response current = api.call("GET", "/api/v1/me", null, customer.token(), Map.of("X-App", "courier/0.3.0"));
        Response otherApp = api.call("GET", "/api/v1/me", null, customer.token(), Map.of("X-App", "customer/0.1.0"));
        Response noHeader = api.get("/api/v1/me", customer.token());
        Response config = api.call("GET", "/api/v1/public/app-config?app=courier", null, null,
                Map.of("X-App", "courier/0.2.9"));

        assertThat(old.status()).isEqualTo(426);
        assertThat(old.code()).isEqualTo("APP_UPDATE_REQUIRED");
        assertThat(current.status()).isEqualTo(200);
        assertThat(otherApp.status()).isEqualTo(200);
        assertThat(noHeader.status()).isEqualTo(200);
        assertThat(config.status()).isEqualTo(200);
        assertThat(config.text("minimumVersion")).isEqualTo("0.3.0");
        assertThat(config.text("latestVersion")).isEqualTo("0.1.0");

        api.patch(key, Map.of("value", "0.1.0", "reason", "Back to default", "version", version + 1), admin.token());
    }

    @Test
    void cors_preflight_from_an_allowed_origin_is_answered() {
        Response preflight = api.call("OPTIONS", "/api/v1/me", null, null, Map.of(
                "Origin", "http://localhost:5174", "Access-Control-Request-Method", "GET",
                "Access-Control-Request-Headers", "authorization,x-app"));

        assertThat(preflight.status()).isEqualTo(200);
        assertThat(preflight.headers().get("access-control-allow-origin")).isEqualTo("http://localhost:5174");
    }
}
