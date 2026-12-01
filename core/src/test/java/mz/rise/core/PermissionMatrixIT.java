package mz.rise.core;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import mz.rise.core.platform.api.security.EndpointRule;
import mz.rise.core.platform.api.security.Permission;
import mz.rise.core.platform.api.security.Role;
import mz.rise.core.support.IntegrationTest;
import mz.rise.core.support.TestApi.Response;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.method.HandlerMethod;
import org.springframework.web.servlet.mvc.method.RequestMappingInfo;
import org.springframework.web.servlet.mvc.method.annotation.RequestMappingHandlerMapping;

/**
 * NFR-1: every API endpoint is called with every role (and without a token) and the outcome
 * must match the Permissions matrix as declared in {@link Permission}: 401 without a token on
 * protected endpoints, 403 for roles without the permission, and neither for allowed roles.
 */
class PermissionMatrixIT extends IntegrationTest {

    /** One discovered endpoint. */
    record Endpoint(String method, String path, HandlerMethod handler) {

        String describe() {
            return method + " " + path + " (" + handler.getShortLogMessage() + ")";
        }
    }

    @Autowired
    @Qualifier("requestMappingHandlerMapping")
    RequestMappingHandlerMapping mappings;

    private List<Endpoint> endpoints() {
        List<Endpoint> found = new ArrayList<>();
        for (Map.Entry<RequestMappingInfo, HandlerMethod> entry : mappings.getHandlerMethods().entrySet()) {
            HandlerMethod handler = entry.getValue();
            if (!handler.getBeanType().getPackageName().startsWith("mz.rise.")) {
                continue;
            }
            RequestMappingInfo info = entry.getKey();
            for (String pattern : info.getPatternValues()) {
                for (RequestMethod method : info.getMethodsCondition().getMethods()) {
                    found.add(new Endpoint(method.name(), concrete(pattern), handler));
                }
            }
        }
        assertThat(found).as("API endpoints discovered").hasSizeGreaterThanOrEqualTo(20);
        return found;
    }

    private static String concrete(String pattern) {
        return pattern.replace("{id}", UUID.randomUUID().toString())
                .replace("{key}", "auth.code.length")
                .replaceAll("\\{[^}]+}", "x");
    }

    @Test
    void NFR_1_every_endpoint_declares_its_access_rule() {
        List<String> unmarked = endpoints().stream()
                .filter(e -> EndpointRule.of(e.handler().getMethod()).isEmpty())
                .map(Endpoint::describe)
                .toList();

        assertThat(unmarked).as("endpoints without @PublicEndpoint, @AuthenticatedEndpoint or @RequiresPermission")
                .isEmpty();
    }

    @Test
    void NFR_1_every_endpoint_checks_role() {
        List<String> failures = new ArrayList<>();
        for (Endpoint endpoint : endpoints()) {
            EndpointRule rule = EndpointRule.of(endpoint.handler().getMethod()).orElseThrow();
            Map<String, Optional<Role>> callers = new LinkedHashMap<>();
            callers.put("anonymous", Optional.empty());
            for (Role role : Role.values()) {
                callers.put(role.code(), Optional.of(role));
            }
            callers.forEach((name, role) -> {
                String token = role.map(this::tokenFor).orElse(null);
                Response response = api.call(endpoint.method(), endpoint.path(),
                        endpoint.method().equals("GET") ? null : "{}", token, Map.of());
                int status = response.status();
                String expected = expected(rule, role);
                boolean ok = switch (expected) {
                    case "401" -> status == 401;
                    case "403" -> status == 403 && "FORBIDDEN".equals(response.code());
                    default -> status != 401 && !(status == 403 && "FORBIDDEN".equals(response.code()));
                };
                if (!ok) {
                    failures.add(endpoint.describe() + " as " + name + ": expected " + expected + ", got " + status
                            + " " + response.code());
                }
            });
        }

        assertThat(failures).isEmpty();
    }

    @Test
    void NFR_1_staff_management_is_for_the_platform_admin_only() {
        for (Role role : Role.values()) {
            Response response = api.get("/api/v1/admin/staff", tokenFor(role));
            assertThat(response.status()).as(role.code()).isEqualTo(role == Role.PLATFORM_ADMIN ? 200 : 403);
        }
    }

    /** "401", "403" or "allowed" from the declared rule and the matrix. */
    private static String expected(EndpointRule rule, Optional<Role> role) {
        if (rule.kind() == EndpointRule.Kind.PUBLIC) {
            return "allowed";
        }
        if (role.isEmpty()) {
            return "401";
        }
        if (rule.kind() == EndpointRule.Kind.AUTHENTICATED) {
            return role.get() == Role.GUEST ? "403" : "allowed";
        }
        return rule.permission().allows(role.get()) ? "allowed" : "403";
    }

    /** A fresh session per call, so calls such as logout do not affect the next ones. */
    private String tokenFor(Role role) {
        if (role == Role.GUEST) {
            return accounts.guestToken();
        }
        return accounts.withRole(role).token();
    }
}
