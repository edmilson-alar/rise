package mz.rise.core.identity.internal.staff;

import mz.rise.core.identity.internal.SignInTarget;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.argon2.Argon2PasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

/** Argon2id password hashing and the start-up bootstrap of the first platform admin. */
@Configuration
class StaffConfig {

    private static final Logger log = LoggerFactory.getLogger(StaffConfig.class);

    @Bean
    PasswordEncoder passwordEncoder() {
        return Argon2PasswordEncoder.defaultsForSpringSecurity_v5_8();
    }

    /**
     * When no active platform admin exists and RISE_BOOTSTRAP_ADMIN_EMAIL and
     * RISE_BOOTSTRAP_ADMIN_PASSWORD are set, creates that platform admin. The password is never logged.
     */
    @Bean
    ApplicationRunner bootstrapPlatformAdmin(StaffCredentials credentials, StaffDirectory directory,
            PasswordEncoder passwords, @Value("${rise.bootstrap.admin-email:}") String email,
            @Value("${rise.bootstrap.admin-password:}") String password) {
        return args -> {
            if (credentials.anyActivePlatformAdmin()) {
                return;
            }
            if (email.isBlank() || password.isBlank()) {
                log.warn("No platform admin exists. Set RISE_BOOTSTRAP_ADMIN_EMAIL and RISE_BOOTSTRAP_ADMIN_PASSWORD "
                        + "to create one at start-up.");
                return;
            }
            if (password.length() < StaffSignIn.MIN_PASSWORD_LENGTH) {
                log.error("RISE_BOOTSTRAP_ADMIN_PASSWORD needs at least {} characters; no platform admin created.",
                        StaffSignIn.MIN_PASSWORD_LENGTH);
                return;
            }
            directory.bootstrapAdmin(email, passwords.encode(password));
            log.info("Bootstrap: created platform admin {} (no platform admin existed)", SignInTarget.mask(email.trim()
                    .toLowerCase()));
        };
    }
}
