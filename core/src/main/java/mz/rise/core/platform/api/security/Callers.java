package mz.rise.core.platform.api.security;

import java.util.Optional;

import mz.rise.core.platform.api.ErrorCode;
import mz.rise.core.platform.api.RiseException;

import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

/** Access to the caller of the current request. */
public final class Callers {

    private Callers() {
    }

    public static Optional<CallerScope> current() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication != null && authentication.getPrincipal() instanceof CallerScope caller) {
            return Optional.of(caller);
        }
        return Optional.empty();
    }

    /** The signed-in caller (not a guest); AUTH_REQUIRED otherwise. */
    public static CallerScope require() {
        CallerScope caller = current().orElseThrow(() -> RiseException.of(ErrorCode.AUTH_REQUIRED));
        if (caller.isGuest()) {
            throw RiseException.of(ErrorCode.FORBIDDEN);
        }
        return caller;
    }
}
