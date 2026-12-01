package mz.rise.core.platform.web;

import java.util.Map;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * Implements {@code GET /api/v1/public/ping} from contracts/openapi/rise-api.yaml.
 * Replaced by the generated interface once the OpenAPI generator is wired in (Sprint 1).
 */
@RestController
public class PingController {

    private final String version;

    public PingController(@Value("${rise.version:0.1.0}") String version) {
        this.version = version;
    }

    @GetMapping("/api/v1/public/ping")
    public Map<String, String> ping() {
        return Map.of("status", "ok", "service", "rise-core", "version", version);
    }
}
