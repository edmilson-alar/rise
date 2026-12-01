package mz.rise.core.support;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.LinkedHashMap;
import java.util.Map;

import org.springframework.boot.test.context.TestComponent;
import org.springframework.core.env.Environment;

import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/** Plain HTTP calls to the running core, so the whole filter chain is exercised. */
@TestComponent
public class TestApi {

    /** A response with its JSON body (empty object when there is none). */
    public record Response(int status, JsonNode body, Map<String, String> headers) {

        public String code() {
            return body.path("code").asString();
        }

        public String text(String field) {
            return body.path(field).asString();
        }
    }

    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(10)).build();
    private final JsonMapper json = JsonMapper.builder().build();
    private final Environment environment;

    public TestApi(Environment environment) {
        this.environment = environment;
    }

    public Response get(String path, String token) {
        return call("GET", path, null, token, Map.of());
    }

    public Response post(String path, Object body) {
        return call("POST", path, body, null, Map.of());
    }

    public Response post(String path, Object body, String token) {
        return call("POST", path, body, token, Map.of());
    }

    public Response patch(String path, Object body, String token) {
        return call("PATCH", path, body, token, Map.of());
    }

    public Response call(String method, String path, Object body, String token, Map<String, String> headers) {
        try {
            String port = environment.getRequiredProperty("local.server.port");
            HttpRequest.Builder request = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path))
                    .timeout(Duration.ofSeconds(30));
            String payload = body == null ? null : (body instanceof String s ? s : json.writeValueAsString(body));
            request.method(method, payload == null ? HttpRequest.BodyPublishers.noBody()
                    : HttpRequest.BodyPublishers.ofString(payload));
            if (payload != null) {
                request.header("Content-Type", "application/json");
            }
            if (token != null) {
                request.header("Authorization", "Bearer " + token);
            }
            headers.forEach(request::header);
            HttpResponse<String> response = http.send(request.build(), HttpResponse.BodyHandlers.ofString());
            JsonNode node = response.body() == null || response.body().isBlank()
                    ? json.createObjectNode() : json.readTree(response.body());
            Map<String, String> out = new LinkedHashMap<>();
            response.headers().map().forEach((k, v) -> out.put(k.toLowerCase(), String.join(",", v)));
            return new Response(response.statusCode(), node, out);
        } catch (IOException e) {
            throw new IllegalStateException(e);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new IllegalStateException(e);
        }
    }

    public static Map<String, Object> device() {
        return Map.of("installationId", "test-device-" + System.nanoTime(), "platform", "android",
                "appVersion", "0.2.0");
    }
}
