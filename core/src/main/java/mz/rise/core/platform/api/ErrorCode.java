package mz.rise.core.platform.api;

import org.springframework.http.HttpStatus;

/**
 * Stable error codes returned in the {@code code} field of RFC 7807 problems.
 * Messages live in messages_pt.properties (default) and messages_en.properties.
 */
public enum ErrorCode {
    VALIDATION_FAILED(HttpStatus.BAD_REQUEST),
    AUTH_INVALID_PHONE(HttpStatus.BAD_REQUEST),
    AUTH_INVALID_EMAIL(HttpStatus.BAD_REQUEST),
    AUTH_TOO_MANY_REQUESTS(HttpStatus.TOO_MANY_REQUESTS),
    AUTH_RESEND_TOO_SOON(HttpStatus.TOO_MANY_REQUESTS),
    AUTH_CODE_INVALID(HttpStatus.BAD_REQUEST),
    AUTH_CODE_EXPIRED(HttpStatus.BAD_REQUEST),
    AUTH_CODE_LOCKED(HttpStatus.LOCKED),
    AUTH_USER_BLOCKED(HttpStatus.FORBIDDEN),
    AUTH_NO_ACCESS(HttpStatus.FORBIDDEN),
    AUTH_BAD_CREDENTIALS(HttpStatus.UNAUTHORIZED),
    AUTH_ACCOUNT_LOCKED(HttpStatus.LOCKED),
    AUTH_CHALLENGE_INVALID(HttpStatus.BAD_REQUEST),
    AUTH_PASSWORD_WEAK(HttpStatus.BAD_REQUEST),
    AUTH_LINK_INVALID(HttpStatus.BAD_REQUEST),
    AUTH_REFRESH_INVALID(HttpStatus.UNAUTHORIZED),
    AUTH_REFRESH_REUSED(HttpStatus.UNAUTHORIZED),
    AUTH_REQUIRED(HttpStatus.UNAUTHORIZED),
    FORBIDDEN(HttpStatus.FORBIDDEN),
    NOT_FOUND(HttpStatus.NOT_FOUND),
    CONFLICT_VERSION(HttpStatus.CONFLICT),
    STAFF_EMAIL_TAKEN(HttpStatus.CONFLICT),
    STAFF_SELF_CHANGE(HttpStatus.FORBIDDEN),
    SETTING_OUT_OF_RANGE(HttpStatus.BAD_REQUEST),
    APP_UPDATE_REQUIRED(HttpStatus.UPGRADE_REQUIRED),
    INTERNAL_ERROR(HttpStatus.INTERNAL_SERVER_ERROR);

    private final HttpStatus status;

    ErrorCode(HttpStatus status) {
        this.status = status;
    }

    public HttpStatus status() {
        return status;
    }

    /** Problem type URI, for example https://rise.co.mz/problems/auth-code-locked. */
    public String typeUri() {
        return "https://rise.co.mz/problems/" + name().toLowerCase().replace('_', '-');
    }
}
