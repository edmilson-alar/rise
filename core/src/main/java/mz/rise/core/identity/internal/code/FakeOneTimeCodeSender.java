package mz.rise.core.identity.internal.code;

import java.util.Map;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;

import mz.rise.core.identity.api.OneTimeCodeSender;
import mz.rise.core.identity.internal.SignInTarget;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * Fake delivery used until the WhatsApp, SMS and email providers are connected. It sends
 * nothing and logs one line per code at INFO, which is how testers read codes on staging:
 * {@code FAKE-CODE app=customer channel=whatsapp target=+258 84 *** **67 code=4821}.
 * Active while {@code rise.delivery.codes=fake} (the default).
 */
public class FakeOneTimeCodeSender implements OneTimeCodeSender {

    private static final Logger log = LoggerFactory.getLogger(FakeOneTimeCodeSender.class);

    private final Map<String, String> lastCodes = new ConcurrentHashMap<>();

    @Override
    public void send(CodeMessage message) {
        lastCodes.put(message.target(), message.code());
        log.info("FAKE-CODE app={} channel={} target={} code={}", message.app(), message.channel().code(),
                SignInTarget.mask(message.target()), message.code());
    }

    /** The last code "sent" to a target (automated tests). */
    public Optional<String> lastCodeFor(String target) {
        return Optional.ofNullable(lastCodes.get(target));
    }
}
