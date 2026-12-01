package mz.rise.core.platform.web;

import java.io.IOException;
import java.util.Locale;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import mz.rise.contract.model.FieldError;
import mz.rise.contract.model.Problem;
import mz.rise.core.platform.api.ProblemResponses;
import mz.rise.core.platform.api.RiseException;

import org.springframework.context.MessageSource;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.LocaleResolver;

import tools.jackson.databind.json.JsonMapper;

/**
 * Builds RFC 7807 problems (contract schema Problem) with title and detail in the caller's
 * language (Accept-Language pt, the default, or en). Message arguments: {0} minutes and
 * {1} seconds to wait, {2} attempts left.
 */
@Component
class ProblemFactory implements ProblemResponses {

    static final MediaType PROBLEM_JSON = MediaType.APPLICATION_PROBLEM_JSON;

    private final MessageSource messages;
    private final LocaleResolver localeResolver;
    private final JsonMapper json;

    ProblemFactory(MessageSource messages, LocaleResolver localeResolver, JsonMapper json) {
        this.messages = messages;
        this.localeResolver = localeResolver;
        this.json = json;
    }

    Problem build(RiseException error, Locale locale) {
        String code = error.code().name();
        Integer retry = error.retryAfterSeconds();
        Object[] args = {
            retry == null ? "" : String.valueOf((retry + 59) / 60),
            retry == null ? "" : String.valueOf(retry),
            error.attemptsLeft() == null ? "" : String.valueOf(error.attemptsLeft())
        };
        Problem problem = new Problem()
                .type(error.code().typeUri())
                .title(messages.getMessage("problem." + code + ".title", null, code, locale))
                .status(error.status().value())
                .detail(messages.getMessage("problem." + code + ".detail", args, code, locale))
                .code(code)
                .retryAfterSeconds(retry)
                .attemptsLeft(error.attemptsLeft());
        problem.fields(error.fields().isEmpty() ? null : error.fields().stream()
                .map(f -> new FieldError().field(f.field()).message(f.message()))
                .toList());
        return problem;
    }

    Problem build(RiseException error, HttpServletRequest request) {
        return build(error, localeResolver.resolveLocale(request));
    }

    @Override
    public void write(HttpServletRequest request, HttpServletResponse response, RiseException error)
            throws IOException {
        Problem problem = build(error, request);
        response.setStatus(error.status().value());
        response.setContentType(PROBLEM_JSON.toString());
        response.setCharacterEncoding("UTF-8");
        if (error.retryAfterSeconds() != null) {
            response.setHeader("Retry-After", String.valueOf(error.retryAfterSeconds()));
        }
        json.writeValue(response.getOutputStream(), problem);
    }
}
