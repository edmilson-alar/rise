package mz.rise.core.platform.api;

import java.util.List;

import org.springframework.http.HttpStatus;

/**
 * A business error with a stable {@link ErrorCode}. The platform turns it into an
 * RFC 7807 problem with a message in the caller's language.
 */
public class RiseException extends RuntimeException {

    private final ErrorCode code;
    private final HttpStatus status;
    private final Integer retryAfterSeconds;
    private final Integer attemptsLeft;
    private final List<FieldProblem> fields;

    public RiseException(ErrorCode code) {
        this(code, null, null, null, List.of());
    }

    private RiseException(ErrorCode code, HttpStatus status, Integer retryAfterSeconds, Integer attemptsLeft,
            List<FieldProblem> fields) {
        super(code.name());
        this.code = code;
        this.status = status != null ? status : code.status();
        this.retryAfterSeconds = retryAfterSeconds;
        this.attemptsLeft = attemptsLeft;
        this.fields = List.copyOf(fields);
    }

    public static RiseException of(ErrorCode code) {
        return new RiseException(code);
    }

    /** The caller can try again after the given number of seconds. */
    public static RiseException retryAfter(ErrorCode code, long seconds) {
        return new RiseException(code, null, (int) Math.max(1, seconds), null, List.of());
    }

    public static RiseException attemptsLeft(ErrorCode code, int attemptsLeft) {
        return new RiseException(code, null, null, attemptsLeft, List.of());
    }

    public static RiseException invalidFields(List<FieldProblem> fields) {
        return new RiseException(ErrorCode.VALIDATION_FAILED, null, null, null, fields);
    }

    /** Same error with another HTTP status (for example a lock reported while requesting a code). */
    public RiseException withStatus(HttpStatus newStatus) {
        return new RiseException(code, newStatus, retryAfterSeconds, attemptsLeft, fields);
    }

    public ErrorCode code() {
        return code;
    }

    public HttpStatus status() {
        return status;
    }

    public Integer retryAfterSeconds() {
        return retryAfterSeconds;
    }

    public Integer attemptsLeft() {
        return attemptsLeft;
    }

    public List<FieldProblem> fields() {
        return fields;
    }

    /** One invalid field of a VALIDATION_FAILED problem. */
    public record FieldProblem(String field, String message) {
    }
}
