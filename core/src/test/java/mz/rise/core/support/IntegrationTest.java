package mz.rise.core.support;

import java.time.Duration;

import org.junit.jupiter.api.BeforeEach;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.wait.strategy.Wait;

/**
 * Base of integration tests: the whole core on a random port against PostgreSQL 16 + PostGIS
 * and Redis 7 in Testcontainers (started once for all tests). The staging seed and a
 * bootstrap platform admin are enabled, as on staging.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT, properties = {
    "rise.environment=test",
    "rise.seed.staging=true",
    "rise.bootstrap.admin-email=" + IntegrationTest.ADMIN_EMAIL,
    "rise.bootstrap.admin-password=" + IntegrationTest.ADMIN_PASSWORD,
})
@Import({TestApi.class, TestAccounts.class, TestEvents.class})
public abstract class IntegrationTest {

    public static final String ADMIN_EMAIL = "admin@rise.test";
    /** Test-only value for the throwaway database of the tests. */
    public static final String ADMIN_PASSWORD = "test-only-admin-password";

    static final GenericContainer<?> POSTGRES = new GenericContainer<>("postgis/postgis:16-3.5-alpine")
            .withEnv("POSTGRES_DB", "rise")
            .withEnv("POSTGRES_USER", "rise")
            .withEnv("POSTGRES_PASSWORD", "rise")
            .withExposedPorts(5432)
            .waitingFor(Wait.forLogMessage(".*database system is ready to accept connections.*", 2)
                    .withStartupTimeout(Duration.ofMinutes(3)));

    static final GenericContainer<?> REDIS = new GenericContainer<>("redis:7-alpine")
            .withExposedPorts(6379)
            .waitingFor(Wait.forListeningPort());

    static {
        POSTGRES.start();
        REDIS.start();
    }

    @DynamicPropertySource
    static void containers(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", () -> "jdbc:postgresql://" + POSTGRES.getHost() + ":"
                + POSTGRES.getMappedPort(5432) + "/rise");
        registry.add("spring.datasource.username", () -> "rise");
        registry.add("spring.datasource.password", () -> "rise");
        registry.add("spring.data.redis.host", REDIS::getHost);
        registry.add("spring.data.redis.port", () -> REDIS.getMappedPort(6379));
    }

    @Autowired
    protected TestApi api;

    @Autowired
    protected TestAccounts accounts;

    @Autowired
    protected TestEvents events;

    @BeforeEach
    void resetCaches() {
        accounts.resetCaches();
    }
}
