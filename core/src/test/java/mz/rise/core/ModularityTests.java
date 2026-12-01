package mz.rise.core;

import org.junit.jupiter.api.Test;
import org.springframework.modulith.core.ApplicationModules;

/** Fails the build when a module reaches into another module's internals or modules form a cycle. */
class ModularityTests {

    private final ApplicationModules modules = ApplicationModules.of(RiseCoreApplication.class);

    @Test
    void modulesRespectTheirBoundaries() {
        modules.verify();
    }
}
