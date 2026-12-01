package mz.rise.core.platform.web;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import mz.rise.core.platform.api.ErrorCode;
import mz.rise.core.platform.api.RiseException;
import mz.rise.core.platform.api.security.CallerScope;
import mz.rise.core.platform.api.security.Callers;
import mz.rise.core.platform.api.security.EndpointRule;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.method.HandlerMethod;
import org.springframework.web.servlet.HandlerInterceptor;

/**
 * Checks every API call against the endpoint's declared rule before the controller runs
 * (NFR-1): unmarked endpoints are refused, protected ones need a signed-in caller (401),
 * the path guard of the audience and the permission from the matrix (403).
 */
class PermissionInterceptor implements HandlerInterceptor {

    private static final Logger log = LoggerFactory.getLogger(PermissionInterceptor.class);

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
        if (!(handler instanceof HandlerMethod method)
                || !method.getBeanType().getPackageName().startsWith("mz.rise.")) {
            return true;
        }
        EndpointRule rule = EndpointRule.of(method.getMethod()).orElseThrow(() -> {
            log.error("Endpoint {} declares no access rule; refusing it (NFR-1)", method.getShortLogMessage());
            return RiseException.of(ErrorCode.FORBIDDEN);
        });
        if (rule.kind() == EndpointRule.Kind.PUBLIC) {
            return true;
        }
        CallerScope caller = Callers.current().orElseThrow(() -> RiseException.of(ErrorCode.AUTH_REQUIRED));
        String path = request.getRequestURI().substring(request.getContextPath().length());
        if (!EndpointRule.audienceAllows(path, caller)) {
            throw RiseException.of(ErrorCode.FORBIDDEN);
        }
        boolean allowed = switch (rule.kind()) {
            case AUTHENTICATED -> !caller.isGuest();
            case PERMISSION -> caller.has(rule.permission());
            case PUBLIC -> true;
        };
        if (!allowed) {
            throw RiseException.of(ErrorCode.FORBIDDEN);
        }
        return true;
    }
}
