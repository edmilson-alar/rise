package mz.rise.core.platform.api;

import java.io.IOException;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/** Writes RFC 7807 problems from servlet filters, where the controller advice does not apply. */
public interface ProblemResponses {

    void write(HttpServletRequest request, HttpServletResponse response, RiseException error) throws IOException;
}
