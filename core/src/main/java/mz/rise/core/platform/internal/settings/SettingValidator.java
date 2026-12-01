package mz.rise.core.platform.internal.settings;

import java.util.regex.Pattern;

import mz.rise.core.platform.api.ErrorCode;
import mz.rise.core.platform.api.RiseException;
import mz.rise.core.platform.api.SettingKey;

/** Checks a new setting value against its type, range and options (SETTING_OUT_OF_RANGE). */
final class SettingValidator {

    private static final Pattern VERSION = Pattern.compile("^\\d{1,6}\\.\\d{1,6}\\.\\d{1,6}$");

    private SettingValidator() {
    }

    static String normalise(SettingKey key, String raw) {
        String value = raw == null ? "" : raw.trim();
        return switch (key.type()) {
            case INTEGER, DURATION, MONEY, PERCENT -> number(key, value);
            case ENUM -> {
                if (!key.options().contains(value)) {
                    throw outOfRange();
                }
                yield value;
            }
            case BOOLEAN -> {
                if (!value.equals("true") && !value.equals("false")) {
                    throw outOfRange();
                }
                yield value;
            }
            case VERSION -> {
                if (!VERSION.matcher(value).matches()) {
                    throw outOfRange();
                }
                yield value;
            }
        };
    }

    private static String number(SettingKey key, String value) {
        long number;
        try {
            number = Long.parseLong(value);
        } catch (NumberFormatException e) {
            throw outOfRange();
        }
        if (key.min() != null && number < Long.parseLong(key.min())) {
            throw outOfRange();
        }
        if (key.max() != null && number > Long.parseLong(key.max())) {
            throw outOfRange();
        }
        return Long.toString(number);
    }

    private static RiseException outOfRange() {
        return RiseException.of(ErrorCode.SETTING_OUT_OF_RANGE);
    }
}
