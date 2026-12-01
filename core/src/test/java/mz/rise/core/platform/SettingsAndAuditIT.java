package mz.rise.core.platform;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.util.Map;

import mz.rise.core.platform.api.AuditLog;
import mz.rise.core.platform.api.AuditRecord;
import mz.rise.core.platform.api.SettingKey;
import mz.rise.core.platform.api.Settings;
import mz.rise.core.platform.api.security.Role;
import mz.rise.core.support.IntegrationTest;
import mz.rise.core.support.TestAccounts.Account;
import mz.rise.core.support.TestApi.Response;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;

/** Settings with history and the insert-only audit log (S2-07, ADM-3). */
class SettingsAndAuditIT extends IntegrationTest {

    @Autowired
    JdbcClient jdbc;

    @Autowired
    Settings settings;

    @Autowired
    AuditLog audit;

    @Test
    void settings_list_every_registered_setting_with_its_rules() {
        Account admin = accounts.withRole(Role.PLATFORM_ADMIN);

        Response list = api.get("/api/v1/admin/settings", admin.token());

        assertThat(list.status()).isEqualTo(200);
        assertThat(list.body().size()).isEqualTo(SettingKey.values().length);
        var codeLength = list.body().valueStream().filter(s -> s.path("key").asString().equals("auth.code.length"))
                .findFirst().orElseThrow();
        assertThat(codeLength.path("value").asString()).isEqualTo("4");
        assertThat(codeLength.path("type").asString()).isEqualTo("integer");
        assertThat(codeLength.path("group").asString()).isEqualTo("Sign-in");
    }

    @Test
    void ADM_3_setting_changes_keep_history_and_are_audited_with_before_after_and_reason() {
        Account admin = accounts.withRole(Role.PLATFORM_ADMIN);
        String path = "/api/v1/admin/settings/dispatch.offer-timeout";

        Response outOfRange = api.patch(path, Map.of("value", "500", "reason", "Too long", "version", 0),
                admin.token());
        Response changed = api.patch(path, Map.of("value", "60", "reason", "Couriers need more time",
                "version", 0), admin.token());
        Response stale = api.patch(path, Map.of("value", "50", "reason", "Again", "version", 0), admin.token());

        assertThat(outOfRange.status()).isEqualTo(400);
        assertThat(outOfRange.code()).isEqualTo("SETTING_OUT_OF_RANGE");
        assertThat(changed.status()).isEqualTo(200);
        assertThat(changed.text("value")).isEqualTo("60");
        assertThat(changed.body().path("version").asLong()).isEqualTo(1);
        assertThat(stale.status()).isEqualTo(409);
        assertThat(stale.code()).isEqualTo("CONFLICT_VERSION");
        assertThat(settings.value(SettingKey.DISPATCH_OFFER_TIMEOUT)).isEqualTo("60");

        Response history = api.get(path + "/history", admin.token());
        assertThat(history.body().get(0).path("previousValue").asString()).isEqualTo("45");
        assertThat(history.body().get(0).path("reason").asString()).isEqualTo("Couriers need more time");

        Response entries = api.get("/api/v1/admin/audit?action=setting.changed&recordId=dispatch.offer-timeout",
                admin.token());
        var entry = entries.body().path("items").get(0);
        assertThat(entry.path("actorId").asString()).isEqualTo(admin.id().toString());
        assertThat(entry.path("before").path("value").asString()).isEqualTo("45");
        assertThat(entry.path("after").path("value").asString()).isEqualTo("60");
        assertThat(entry.path("reason").asString()).isEqualTo("Couriers need more time");
        assertThat(entry.path("ip").asString()).isNotBlank();
    }

    @Test
    void unknown_settings_are_not_found() {
        Account admin = accounts.withRole(Role.PLATFORM_ADMIN);

        Response missing = api.patch("/api/v1/admin/settings/no.such.setting",
                Map.of("value", "1", "reason", "Test", "version", 0), admin.token());

        assertThat(missing.status()).isEqualTo(404);
        assertThat(missing.code()).isEqualTo("NOT_FOUND");
    }

    @Test
    void ADM_3_audit_entries_cannot_be_changed() {
        audit.record(AuditRecord.bySystem("test.recorded", "test", "immutable", null, Map.of("a", 1), "Test"));

        assertThatThrownBy(() -> jdbc.sql("UPDATE platform.audit_entry SET reason = 'changed' WHERE record_id = 'immutable'")
                .update()).hasMessageContaining("cannot be changed");
        assertThatThrownBy(() -> jdbc.sql("DELETE FROM platform.audit_entry WHERE record_id = 'immutable'").update())
                .hasMessageContaining("cannot be changed");
        assertThatThrownBy(() -> jdbc.sql("TRUNCATE platform.audit_entry").update())
                .hasMessageContaining("cannot be changed");
        assertThat(jdbc.sql("SELECT reason FROM platform.audit_entry WHERE record_id = 'immutable'")
                .query(String.class).single()).isEqualTo("Test");
    }

    @Test
    void ADM_3_the_api_offers_no_way_to_change_audit_entries() {
        Account admin = accounts.withRole(Role.PLATFORM_ADMIN);

        for (String method : new String[] {"POST", "PUT", "PATCH", "DELETE"}) {
            Response response = api.call(method, "/api/v1/admin/audit", Map.of(), admin.token(), Map.of());
            assertThat(response.status()).as(method).isEqualTo(405);
        }
    }

    @Test
    void audit_search_filters_and_pages() {
        Account finance = accounts.withRole(Role.FINANCE_OFFICER);
        for (int i = 0; i < 3; i++) {
            audit.record(AuditRecord.bySystem("test.paged", "paged", "p" + i, null, null, null));
        }

        Response page = api.get("/api/v1/admin/audit?recordType=paged&size=2&page=0", finance.token());

        assertThat(page.status()).isEqualTo(200);
        assertThat(page.body().path("total").asLong()).isEqualTo(3);
        assertThat(page.body().path("items").size()).isEqualTo(2);
        assertThat(page.body().path("items").get(0).path("actorName").asString()).isEqualTo("System");
    }
}
