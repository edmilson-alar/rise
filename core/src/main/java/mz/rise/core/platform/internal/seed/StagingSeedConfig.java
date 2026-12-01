package mz.rise.core.platform.internal.seed;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.flyway.autoconfigure.FlywayConfigurationCustomizer;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * Staging test data: when RISE_SEED_STAGING=true, Flyway also runs the scripts in
 * {@code classpath:db/seed} (repeatable migrations, safe to run again). Never set it in production.
 */
@Configuration
class StagingSeedConfig {

    private static final Logger log = LoggerFactory.getLogger(StagingSeedConfig.class);
    static final String SEED_LOCATION = "classpath:db/seed";

    @Bean
    FlywayConfigurationCustomizer stagingSeedLocation(@Value("${rise.seed.staging:false}") boolean seed,
            @Value("${spring.flyway.locations:classpath:db/migration}") List<String> locations) {
        return configuration -> {
            if (!seed) {
                return;
            }
            List<String> all = new ArrayList<>(locations);
            all.add(SEED_LOCATION);
            configuration.locations(all.toArray(String[]::new));
            log.warn("RISE_SEED_STAGING=true: loading staging test data from {}", SEED_LOCATION);
        };
    }
}
