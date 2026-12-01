package mz.rise.core.platform.web;

import mz.rise.contract.api.PlatformApi;
import mz.rise.contract.model.AppConfig;
import mz.rise.contract.model.AppKind;
import mz.rise.contract.model.Ping;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RestController;

/** Implements {@code GET /api/v1/public/ping}, generated from contracts/openapi/rise-api.yaml. */
@RestController
public class PingController implements PlatformApi {

    private final String version;

    public PingController(@Value("${rise.version:0.1.0}") String version) {
        this.version = version;
    }

    @Override
    public ResponseEntity<Ping> ping() {
        return ResponseEntity.ok(new Ping("ok", "rise-core", version));
    }

    /** Implemented with the identity work (S2-08); answers 501 until then. */
    @Override
    public ResponseEntity<AppConfig> getAppConfig(AppKind app) {
        return ResponseEntity.status(HttpStatus.NOT_IMPLEMENTED).build();
    }
}
