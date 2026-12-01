package mz.rise.core.platform.api;

import java.nio.ByteBuffer;
import java.security.SecureRandom;
import java.util.UUID;

/** Generates uuid v7 ids (time-ordered, RFC 9562), the key type of every table. */
public final class Ids {

    private static final SecureRandom RANDOM = new SecureRandom();

    private Ids() {
    }

    public static UUID newId() {
        long millis = System.currentTimeMillis();
        byte[] random = new byte[10];
        RANDOM.nextBytes(random);
        long high = (millis << 16) | 0x7000L | ((random[0] & 0x0FL) << 8) | (random[1] & 0xFFL);
        long low = ByteBuffer.wrap(random, 2, 8).getLong();
        low = (low & 0x3FFFFFFFFFFFFFFFL) | 0x8000000000000000L;
        return new UUID(high, low);
    }
}
