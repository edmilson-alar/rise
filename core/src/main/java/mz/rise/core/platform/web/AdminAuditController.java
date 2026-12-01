package mz.rise.core.platform.web;

import java.time.OffsetDateTime;
import java.util.UUID;

import mz.rise.contract.api.AdminAuditApi;
import mz.rise.contract.model.AuditEntry;
import mz.rise.contract.model.AuditEntryPage;
import mz.rise.core.platform.api.security.Permission;
import mz.rise.core.platform.api.security.RequiresPermission;
import mz.rise.core.platform.internal.audit.JdbcAuditLog;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RestController;

/** Read-only audit log search (ADM-3, screen A-24). There is no endpoint that changes entries. */
@RestController
class AdminAuditController implements AdminAuditApi {

    private final JdbcAuditLog audit;

    AdminAuditController(JdbcAuditLog audit) {
        this.audit = audit;
    }

    @Override
    @RequiresPermission(Permission.AUDIT_VIEW)
    public ResponseEntity<AuditEntryPage> listAuditEntries(Integer page, Integer size, UUID actorId,
            String recordType, String recordId, String action, OffsetDateTime from, OffsetDateTime to) {
        int p = page == null ? 0 : page;
        int s = size == null ? 20 : size;
        var result = audit.search(new JdbcAuditLog.Filter(actorId, blankToNull(recordType), blankToNull(recordId),
                blankToNull(action), from, to), p, s);
        return ResponseEntity.ok(new AuditEntryPage()
                .items(result.items().stream().map(AdminAuditController::toApi).toList())
                .page(p)
                .size(s)
                .total(result.total()));
    }

    private static AuditEntry toApi(JdbcAuditLog.Entry e) {
        return new AuditEntry()
                .id(e.id())
                .at(e.at())
                .actorId(e.actorId())
                .actorName(e.actorName())
                .action(e.action())
                .recordType(e.recordType())
                .recordId(e.recordId())
                .before(e.before())
                .after(e.after())
                .reason(e.reason())
                .ip(e.ip());
    }

    private static String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value;
    }
}
