package mz.rise.core.platform.web;

import java.util.List;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

/**
 * Lets the web apps (Merchant Portal, Rise Admin) call the API from their own hostnames.
 * Allowed origins come from RISE_CORS_ORIGINS (comma-separated), set per environment.
 * Mobile apps are not browsers and are not affected.
 *
 * <p>The same rules are given to Spring Security (the {@link CorsConfigurationSource} bean,
 * so preflight requests are answered before authentication) and to Spring MVC.
 */
@Configuration
class CorsConfig implements WebMvcConfigurer {

    private final CorsConfiguration rules;

    CorsConfig(@Value("${rise.cors.allowed-origins}") List<String> allowedOrigins) {
        CorsConfiguration cors = new CorsConfiguration();
        cors.setAllowedOrigins(List.copyOf(allowedOrigins));
        cors.setAllowedMethods(List.of("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"));
        cors.setAllowedHeaders(List.of("*"));
        cors.setExposedHeaders(List.of("Location", "Retry-After"));
        cors.setMaxAge(3600L);
        this.rules = cors;
    }

    @Bean
    CorsConfigurationSource corsConfigurationSource() {
        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/api/**", rules);
        return source;
    }

    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/api/**")
                .allowedOrigins(rules.getAllowedOrigins().toArray(String[]::new))
                .allowedMethods(rules.getAllowedMethods().toArray(String[]::new))
                .allowedHeaders("*")
                .exposedHeaders(rules.getExposedHeaders().toArray(String[]::new))
                .maxAge(3600);
    }
}
