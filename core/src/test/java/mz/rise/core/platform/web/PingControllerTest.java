package mz.rise.core.platform.web;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class PingControllerTest {

    @Test
    void pingReportsServiceAndVersion() {
        var response = new PingController("1.2.3").ping();

        assertThat(response.getStatusCode().value()).isEqualTo(200);
        assertThat(response.getBody()).isNotNull();
        assertThat(response.getBody().getStatus()).isEqualTo("ok");
        assertThat(response.getBody().getService()).isEqualTo("rise-core");
        assertThat(response.getBody().getVersion()).isEqualTo("1.2.3");
    }
}
