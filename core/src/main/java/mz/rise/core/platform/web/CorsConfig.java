package mz.rise.core.platform.web;

import java.util.List;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

/**
 * Lets the web apps (Merchant Portal, Rise Admin) call the API from their own hostnames.
 * Allowed origins come from RISE_CORS_ORIGINS (comma-separated), set per environment.
 * Mobile apps are not browsers and are not affected.
 */
@Configuration
class CorsConfig implements WebMvcConfigurer {

    private final List<String> allowedOrigins;

    CorsConfig(@Value("${rise.cors.allowed-origins}") List<String> allowedOrigins) {
        this.allowedOrigins = allowedOrigins;
    }

    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/api/**")
                .allowedOrigins(allowedOrigins.toArray(String[]::new))
                .allowedMethods("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS")
                .allowedHeaders("*")
                .exposedHeaders("Location")
                .maxAge(3600);
    }
}
