package mz.rise.core.identity.internal.token;

import java.util.Optional;
import java.util.UUID;

import jakarta.servlet.http.HttpServletRequest;

import mz.rise.core.identity.internal.session.SessionCache;
import mz.rise.core.platform.api.ErrorCode;
import mz.rise.core.platform.api.ProblemResponses;
import mz.rise.core.platform.api.RiseException;
import mz.rise.core.platform.api.security.CallerAuthentication;
import mz.rise.core.platform.api.security.CallerScope;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.convert.converter.Converter;
import org.springframework.security.authentication.AbstractAuthenticationToken;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.oauth2.jwt.BadJwtException;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.server.resource.InvalidBearerTokenException;
import org.springframework.security.oauth2.server.resource.web.BearerTokenResolver;
import org.springframework.security.oauth2.server.resource.web.DefaultBearerTokenResolver;
import org.springframework.security.web.AuthenticationEntryPoint;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.access.AccessDeniedHandler;

/**
 * Stateless Spring Security set-up: bearer access tokens (EdDSA JWT) are verified by the
 * resource server, then the session is checked through {@link SessionCache}. Authorisation is
 * done per endpoint by the platform's permission interceptor ({@code @RequiresPermission},
 * {@code @PublicEndpoint}, {@code @AuthenticatedEndpoint}); unmarked endpoints are refused.
 * Bearer tokens are ignored on /public and sign-in endpoints so an expired token never blocks
 * signing in again.
 */
@Configuration
class SecurityConfig {

    @Bean
    JwtKeys jwtKeys(@Value("${rise.jwt.private-key:}") String privateKey,
            @Value("${rise.jwt.previous-public-keys:}") String previousPublicKeys,
            @Value("${rise.environment:local}") String environment) {
        return JwtKeys.load(privateKey, previousPublicKeys, environment);
    }

    @Bean
    JwtDecoder jwtDecoder(TokenService tokens) {
        return token -> {
            TokenService.Claims claims = tokens.verify(token)
                    .orElseThrow(() -> new BadJwtException("Invalid or expired token"));
            return Jwt.withTokenValue(token)
                    .headers(h -> h.putAll(claims.headers()))
                    .claims(c -> c.putAll(claims.all()))
                    .issuedAt(claims.issuedAt())
                    .expiresAt(claims.expiresAt())
                    .build();
        };
    }

    @Bean
    SecurityFilterChain api(HttpSecurity http, JwtDecoder decoder, SessionCache sessions,
            ProblemResponses problems) throws Exception {
        AuthenticationEntryPoint unauthenticated = (request, response, e) ->
                problems.write(request, response, RiseException.of(ErrorCode.AUTH_REQUIRED));
        AccessDeniedHandler denied = (request, response, e) ->
                problems.write(request, response, RiseException.of(ErrorCode.FORBIDDEN));
        http
                .csrf(c -> c.disable())
                .cors(Customizer.withDefaults())
                .httpBasic(b -> b.disable())
                .formLogin(f -> f.disable())
                .logout(l -> l.disable())
                .requestCache(r -> r.disable())
                .sessionManagement(s -> s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(a -> a.anyRequest().permitAll())
                .exceptionHandling(e -> e.authenticationEntryPoint(unauthenticated).accessDeniedHandler(denied))
                .oauth2ResourceServer(o -> o
                        .bearerTokenResolver(bearerTokens())
                        .authenticationEntryPoint(unauthenticated)
                        .accessDeniedHandler(denied)
                        .jwt(j -> j.decoder(decoder).jwtAuthenticationConverter(converter(sessions))));
        return http.build();
    }

    private static Converter<Jwt, AbstractAuthenticationToken> converter(SessionCache sessions) {
        return jwt -> {
            String type = jwt.getClaimAsString("typ");
            UUID subject = UUID.fromString(jwt.getSubject());
            if (TokenService.TYPE_GUEST.equals(type)) {
                return new CallerAuthentication(CallerScope.guest(subject), jwt.getTokenValue());
            }
            if (!TokenService.TYPE_ACCESS.equals(type) || jwt.getClaimAsString("sid") == null) {
                throw new InvalidBearerTokenException("Not an access token");
            }
            Optional<CallerScope> caller = sessions.resolve(UUID.fromString(jwt.getClaimAsString("sid")),
                    subject);
            return new CallerAuthentication(caller.orElseThrow(
                    () -> new InvalidBearerTokenException("Session ended")), jwt.getTokenValue());
        };
    }

    private static BearerTokenResolver bearerTokens() {
        DefaultBearerTokenResolver standard = new DefaultBearerTokenResolver();
        return (HttpServletRequest request) -> {
            String path = request.getRequestURI().substring(request.getContextPath().length());
            boolean signIn = path.startsWith("/api/v1/auth/") && !path.equals("/api/v1/auth/logout");
            if (signIn || path.startsWith("/api/v1/public/")) {
                return null;
            }
            return standard.resolve(request);
        };
    }
}
