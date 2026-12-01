package mz.rise.core.platform.api;

/**
 * Insert-only audit log of sensitive actions (ADM-3). Entries can never be edited or
 * deleted; the database refuses it. The caller's IP address is added automatically.
 */
public interface AuditLog {

    void record(AuditRecord record);
}
