package mz.rise.core.platform.web;

import static org.assertj.core.api.Assertions.assertThat;

import mz.rise.contract.model.AppKind;
import mz.rise.core.platform.api.SettingKey;
import mz.rise.core.platform.api.Settings;

import org.junit.jupiter.api.Test;

class PingControllerTest {

    private final Settings defaults = SettingKey::defaultValue;

    @Test
    void pingReportsServiceAndVersion() {
        var response = new PingController("1.2.3", defaults).ping();

        assertThat(response.getStatusCode().value()).isEqualTo(200);
        assertThat(response.getBody()).isNotNull();
        assertThat(response.getBody().getStatus()).isEqualTo("ok");
        assertThat(response.getBody().getService()).isEqualTo("rise-core");
        assertThat(response.getBody().getVersion()).isEqualTo("1.2.3");
    }

    @Test
    void appConfigComesFromTheVersionSettings() {
        var body = new PingController("1.2.3", defaults).getAppConfig(AppKind.MERCHANT_PORTAL).getBody();

        assertThat(body).isNotNull();
        assertThat(body.getMinimumVersion()).isEqualTo("0.1.0");
        assertThat(body.getLatestVersion()).isEqualTo("0.1.0");
    }
}
