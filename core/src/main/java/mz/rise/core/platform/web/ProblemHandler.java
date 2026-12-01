package mz.rise.core.platform.web;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

import jakarta.servlet.http.HttpServletRequest;

import mz.rise.contract.model.Problem;
import mz.rise.core.platform.api.ErrorCode;
import mz.rise.core.platform.api.RiseException;
import mz.rise.core.platform.api.RiseException.FieldProblem;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.HttpStatusCode;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.context.request.WebRequest;
import org.springframework.web.method.annotation.HandlerMethodValidationException;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import org.springframework.web.servlet.mvc.method.annotation.ResponseEntityExceptionHandler;

/**
 * The one place that turns errors into RFC 7807 problems (application/problem+json) with a
 * stable code. Validation errors become VALIDATION_FAILED with the invalid fields.
 */
@RestControllerAdvice
class ProblemHandler extends ResponseEntityExceptionHandler {

    private static final Logger log = LoggerFactory.getLogger(ProblemHandler.class);

    private final ProblemFactory problems;

    ProblemHandler(ProblemFactory problems) {
        this.problems = problems;
    }

    @ExceptionHandler(RiseException.class)
    ResponseEntity<Object> rise(RiseException error, HttpServletRequest request) {
        return respond(error, problems.build(error, request));
    }

    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    ResponseEntity<Object> typeMismatch(MethodArgumentTypeMismatchException error, HttpServletRequest request) {
        RiseException rise = RiseException.invalidFields(
                List.of(new FieldProblem(error.getName(), "invalid value")));
        return respond(rise, problems.build(rise, request));
    }

    @ExceptionHandler(Exception.class)
    ResponseEntity<Object> unexpected(Exception error, HttpServletRequest request) {
        log.error("Unexpected error on {} {}", request.getMethod(), request.getRequestURI(), error);
        RiseException rise = RiseException.of(ErrorCode.INTERNAL_ERROR);
        return respond(rise, problems.build(rise, request));
    }

    /** Spring MVC's own exceptions (bad JSON, missing parameters, unknown paths, wrong methods). */
    @Override
    protected ResponseEntity<Object> handleExceptionInternal(Exception ex, Object body,
            HttpHeaders headers, HttpStatusCode statusCode, WebRequest request) {
        RiseException rise = switch (ex) {
            case MethodArgumentNotValidException invalid -> fromBinding(invalid);
            case HandlerMethodValidationException invalid -> fromMethodValidation(invalid);
            default -> fromStatus(statusCode);
        };
        Locale locale = LocaleContextHolder.getLocale();
        Problem problem = problems.build(rise, locale);
        HttpHeaders out = new HttpHeaders();
        out.addAll(headers);
        out.setContentType(ProblemFactory.PROBLEM_JSON);
        return new ResponseEntity<>(problem, out, rise.status());
    }

    private static RiseException fromStatus(HttpStatusCode statusCode) {
        HttpStatus status = HttpStatus.resolve(statusCode.value());
        if (status == HttpStatus.NOT_FOUND) {
            return RiseException.of(ErrorCode.NOT_FOUND);
        }
        if (status != null && status.is5xxServerError()) {
            return RiseException.of(ErrorCode.INTERNAL_ERROR);
        }
        RiseException rise = RiseException.of(ErrorCode.VALIDATION_FAILED);
        return status == null ? rise : rise.withStatus(status);
    }

    private static RiseException fromBinding(MethodArgumentNotValidException invalid) {
        var result = invalid.getBindingResult();
        List<FieldProblem> fields = new ArrayList<>();
        result.getFieldErrors().forEach(f -> fields.add(new FieldProblem(f.getField(), f.getDefaultMessage())));
        result.getGlobalErrors().forEach(g -> fields.add(new FieldProblem(g.getObjectName(), g.getDefaultMessage())));
        // A password that is too short is AUTH_PASSWORD_WEAK (POST /auth/staff/password).
        if ("staffSetPassword".equals(result.getObjectName()) && !fields.isEmpty()
                && fields.stream().allMatch(f -> "password".equals(f.field()))) {
            return RiseException.of(ErrorCode.AUTH_PASSWORD_WEAK);
        }
        return RiseException.invalidFields(fields);
    }

    private static RiseException fromMethodValidation(HandlerMethodValidationException invalid) {
        List<FieldProblem> fields = new ArrayList<>();
        invalid.getParameterValidationResults().forEach(r -> {
            String name = r.getMethodParameter().getParameterName();
            r.getResolvableErrors().forEach(e -> fields.add(new FieldProblem(
                    name == null ? "parameter" : name, e.getDefaultMessage())));
        });
        return RiseException.invalidFields(fields);
    }

    private static ResponseEntity<Object> respond(RiseException error, Problem problem) {
        var builder = ResponseEntity.status(error.status()).contentType(ProblemFactory.PROBLEM_JSON);
        if (error.retryAfterSeconds() != null) {
            builder.header(HttpHeaders.RETRY_AFTER, String.valueOf(error.retryAfterSeconds()));
        }
        return builder.body(problem);
    }
}
