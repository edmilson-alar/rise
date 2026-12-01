package mz.rise.core.platform.web;

import mz.rise.contract.api.PlatformApi;
import mz.rise.contract.model.Ping;

import org.springframework.beans.factory.annotation.Value;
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
}
