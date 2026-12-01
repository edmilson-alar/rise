package mz.rise.core.platform.web;

import java.io.IOException;
import java.util.Optional;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import mz.rise.core.platform.api.ErrorCode;
import mz.rise.core.platform.api.RiseException;
import mz.rise.core.platform.api.SettingKey;
import mz.rise.core.platform.api.Settings;

import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

/**
 * Forced updates: a request with {@code X-App: <app>/<version>} older than the app's minimum
 * version setting gets 426 APP_UPDATE_REQUIRED. Requests without the header, with an unknown
 * app or to /public (so the forced-update screen can read /public/app-config) pass.
 * Runs after the security filters, so CORS headers are already on the response.
 */
@Component
class AppVersionFilter extends OncePerRequestFilter {

    static final String HEADER = "X-App";

    private final Settings settings;
    private final ProblemFactory problems;

    AppVersionFilter(Settings settings, ProblemFactory problems) {
        this.settings = settings;
        this.problems = problems;
    }

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        String path = request.getRequestURI().substring(request.getContextPath().length());
        return !path.startsWith("/api/") || path.startsWith("/api/v1/public/")
                || "OPTIONS".equals(request.getMethod()) || request.getHeader(HEADER) == null;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        if (isOutdated(request.getHeader(HEADER))) {
            problems.write(request, response, RiseException.of(ErrorCode.APP_UPDATE_REQUIRED));
            return;
        }
        chain.doFilter(request, response);
    }

    private boolean isOutdated(String header) {
        int slash = header.indexOf('/');
        if (slash <= 0) {
            return false;
        }
        Optional<SettingKey> minimumKey = SettingKey.minimumVersion(header.substring(0, slash).trim());
        Optional<AppVersion> version = AppVersion.parse(header.substring(slash + 1));
        if (minimumKey.isEmpty() || version.isEmpty()) {
            return false;
        }
        return AppVersion.parse(settings.value(minimumKey.get()))
                .map(minimum -> version.get().compareTo(minimum) < 0)
                .orElse(false);
    }
}
