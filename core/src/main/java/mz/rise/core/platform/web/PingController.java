package mz.rise.core.platform.web;

import mz.rise.contract.api.PlatformApi;
import mz.rise.contract.model.AppConfig;
import mz.rise.contract.model.AppKind;
import mz.rise.contract.model.Ping;
import mz.rise.core.platform.api.SettingKey;
import mz.rise.core.platform.api.Settings;
import mz.rise.core.platform.api.security.PublicEndpoint;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RestController;

/**
 * Implements {@code GET /api/v1/public/ping} and {@code GET /api/v1/public/app-config},
 * generated from contracts/openapi/rise-api.yaml.
 */
@RestController
public class PingController implements PlatformApi {

    private final String version;
    private final Settings settings;

    public PingController(@Value("${rise.version:0.1.0}") String version, Settings settings) {
        this.version = version;
        this.settings = settings;
    }

    @Override
    @PublicEndpoint
    public ResponseEntity<Ping> ping() {
        return ResponseEntity.ok(new Ping("ok", "rise-core", version));
    }

    /** Minimum and latest version of an app, from the app-version settings (forced-update screen). */
    @Override
    @PublicEndpoint
    public ResponseEntity<AppConfig> getAppConfig(AppKind app) {
        String minimum = settings.value(SettingKey.minimumVersion(app.getValue()).orElseThrow());
        String latest = settings.value(SettingKey.latestVersion(app.getValue()).orElseThrow());
        return ResponseEntity.ok(new AppConfig().app(app).minimumVersion(minimum).latestVersion(latest));
    }
}
