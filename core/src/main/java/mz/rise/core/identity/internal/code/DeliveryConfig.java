package mz.rise.core.identity.internal.code;

import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * Chooses the delivery adapters. Fakes are the default everywhere for now
 * (RISE_CODE_DELIVERY=fake, RISE_EMAIL_DELIVERY=fake); a real adapter is enabled by setting
 * the property to its name and providing its bean.
 */
@Configuration
class DeliveryConfig {

    @Bean
    @ConditionalOnProperty(name = "rise.delivery.codes", havingValue = "fake", matchIfMissing = true)
    FakeOneTimeCodeSender fakeOneTimeCodeSender() {
        return new FakeOneTimeCodeSender();
    }

    @Bean
    @ConditionalOnProperty(name = "rise.delivery.emails", havingValue = "fake", matchIfMissing = true)
    FakeEmailSender fakeEmailSender() {
        return new FakeEmailSender();
    }
}
