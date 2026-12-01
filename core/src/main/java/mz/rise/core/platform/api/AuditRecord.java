package mz.rise.core.platform.api;

import java.util.Map;
import java.util.UUID;

import mz.rise.core.platform.api.security.CallerScope;

/**
 * One sensitive action: who (actor id and name, "System" when none), what (action such as
 * {@code staff.role-changed}), on which record, before and after values, and why.
 */
public record AuditRecord(UUID actorId, String actorName, String action, String recordType, String recordId,
        Map<String, Object> before, Map<String, Object> after, String reason) {

    public static final String SYSTEM = "System";

    public static AuditRecord by(CallerScope caller, String action, String recordType, String recordId,
            Map<String, Object> before, Map<String, Object> after, String reason) {
        return new AuditRecord(caller.userId(), caller.displayName(), action, recordType, recordId, before, after,
                reason);
    }

    public static AuditRecord bySystem(String action, String recordType, String recordId,
            Map<String, Object> before, Map<String, Object> after, String reason) {
        return new AuditRecord(null, SYSTEM, action, recordType, recordId, before, after, reason);
    }
}
