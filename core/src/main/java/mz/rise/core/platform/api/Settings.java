package mz.rise.core.platform.api;

import java.time.Duration;

/**
 * The one way to read configurable settings. Values are cached for at most 30 seconds,
 * so a change by a platform admin applies everywhere within that time.
 */
public interface Settings {

    /** Current value as text. */
    String value(SettingKey key);

    default int intValue(SettingKey key) {
        return Integer.parseInt(value(key));
    }

    /** Money settings, in centavos. */
    default long cents(SettingKey key) {
        return Long.parseLong(value(key));
    }

    /** Duration settings, converted from their unit. */
    default Duration duration(SettingKey key) {
        long amount = Long.parseLong(value(key));
        String unit = key.unit() == null ? "seconds" : key.unit();
        return switch (unit) {
            case "seconds" -> Duration.ofSeconds(amount);
            case "minutes" -> Duration.ofMinutes(amount);
            case "hours" -> Duration.ofHours(amount);
            case "days" -> Duration.ofDays(amount);
            default -> throw new IllegalArgumentException(key.key() + " is not a duration");
        };
    }
}
