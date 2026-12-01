package mz.rise.core.identity.internal;

import java.util.Locale;
import java.util.regex.Pattern;

import mz.rise.core.platform.api.ErrorCode;
import mz.rise.core.platform.api.RiseException;

/**
 * A normalised sign-in target: a Mozambican mobile number stored as +258 plus 9 digits
 * starting 84 to 87 (BR-1), or a lower-case email address.
 */
public record SignInTarget(Type type, String value) {

    public enum Type {
        PHONE("phone"), EMAIL("email");

        private final String code;

        Type(String code) {
            this.code = code;
        }

        public String code() {
            return code;
        }
    }

    private static final Pattern LOCAL_MOBILE = Pattern.compile("^8[4-7][0-9]{7}$");
    private static final Pattern EMAIL = Pattern.compile("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$");
    private static final Pattern SEPARATORS = Pattern.compile("[\\s\\-().]");

    public static SignInTarget parse(String raw) {
        if (raw == null || raw.isBlank()) {
            throw RiseException.of(ErrorCode.AUTH_INVALID_PHONE);
        }
        String text = raw.trim();
        return text.contains("@") ? email(text) : phone(text);
    }

    /** BR-1: accepts 84xxxxxxx, +25884xxxxxxx, 25884xxxxxxx and 0025884xxxxxxx (spaces and dashes ignored). */
    public static SignInTarget phone(String raw) {
        String digits = SEPARATORS.matcher(raw == null ? "" : raw).replaceAll("");
        String local;
        if (digits.startsWith("+258")) {
            local = digits.substring(4);
        } else if (digits.startsWith("00258")) {
            local = digits.substring(5);
        } else if (digits.startsWith("258") && digits.length() == 12) {
            local = digits.substring(3);
        } else {
            local = digits;
        }
        if (!LOCAL_MOBILE.matcher(local).matches()) {
            throw RiseException.of(ErrorCode.AUTH_INVALID_PHONE);
        }
        return new SignInTarget(Type.PHONE, "+258" + local);
    }

    public static SignInTarget email(String raw) {
        String email = raw == null ? "" : raw.trim().toLowerCase(Locale.ROOT);
        if (email.length() > 254 || !EMAIL.matcher(email).matches()) {
            throw RiseException.of(ErrorCode.AUTH_INVALID_EMAIL);
        }
        return new SignInTarget(Type.EMAIL, email);
    }

    public boolean isPhone() {
        return type == Type.PHONE;
    }

    /** For logs and screens: +258 84 *** **67 or a***@rise.co.mz. */
    public String masked() {
        return mask(value);
    }

    public static String mask(String value) {
        if (value == null) {
            return "";
        }
        int at = value.indexOf('@');
        if (at > 0) {
            return value.charAt(0) + "***" + value.substring(at);
        }
        if (value.startsWith("+258") && value.length() == 13) {
            return "+258 " + value.substring(4, 6) + " *** **" + value.substring(11);
        }
        return "***";
    }
}
