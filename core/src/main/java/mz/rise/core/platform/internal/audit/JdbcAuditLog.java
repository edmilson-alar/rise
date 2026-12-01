package mz.rise.core.platform.internal.audit;

import java.time.Clock;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import jakarta.servlet.http.HttpServletRequest;

import mz.rise.core.platform.api.AuditLog;
import mz.rise.core.platform.api.AuditRecord;
import mz.rise.core.platform.api.Ids;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.json.JsonMapper;

/** Writes and searches {@code platform.audit_entry}. There is no update or delete, by design (ADM-3). */
@Service
public class JdbcAuditLog implements AuditLog {

    /** One stored entry. */
    public record Entry(UUID id, OffsetDateTime at, UUID actorId, String actorName, String action,
            String recordType, String recordId, Map<String, Object> before, Map<String, Object> after,
            String reason, String ip) {
    }

    /** Search filters; null means any. */
    public record Filter(UUID actorId, String recordType, String recordId, String action, OffsetDateTime from,
            OffsetDateTime to) {
    }

    public record Page(List<Entry> items, long total) {
    }

    private static final TypeReference<Map<String, Object>> MAP = new TypeReference<>() {
    };

    private final JdbcClient jdbc;
    private final JsonMapper json;
    private final Clock clock;

    public JdbcAuditLog(JdbcClient jdbc, JsonMapper json, Clock clock) {
        this.jdbc = jdbc;
        this.json = json;
        this.clock = clock;
    }

    @Override
    public void record(AuditRecord record) {
        jdbc.sql("""
                INSERT INTO platform.audit_entry (id, at, actor_id, actor_name, action, record_type, record_id,
                    before, after, reason, ip)
                VALUES (:id, :at, :actorId, :actorName, :action, :recordType, :recordId,
                    CAST(:before AS jsonb), CAST(:after AS jsonb), :reason, :ip)""")
                .param("id", Ids.newId())
                .param("at", OffsetDateTime.now(clock).withOffsetSameInstant(ZoneOffset.UTC))
                .param("actorId", record.actorId())
                .param("actorName", record.actorName() == null ? AuditRecord.SYSTEM : record.actorName())
                .param("action", record.action())
                .param("recordType", record.recordType())
                .param("recordId", record.recordId())
                .param("before", toJson(record.before()))
                .param("after", toJson(record.after()))
                .param("reason", record.reason())
                .param("ip", currentIp())
                .update();
    }

    public Page search(Filter filter, int page, int size) {
        StringBuilder where = new StringBuilder(" WHERE 1 = 1");
        Map<String, Object> params = new java.util.HashMap<>();
        if (filter.actorId() != null) {
            where.append(" AND actor_id = :actorId");
            params.put("actorId", filter.actorId());
        }
        if (filter.recordType() != null) {
            where.append(" AND record_type = :recordType");
            params.put("recordType", filter.recordType());
        }
        if (filter.recordId() != null) {
            where.append(" AND record_id = :recordId");
            params.put("recordId", filter.recordId());
        }
        if (filter.action() != null) {
            where.append(" AND action = :action");
            params.put("action", filter.action());
        }
        if (filter.from() != null) {
            where.append(" AND at >= :from");
            params.put("from", filter.from());
        }
        if (filter.to() != null) {
            where.append(" AND at < :to");
            params.put("to", filter.to());
        }
        long total = jdbc.sql("SELECT count(*) FROM platform.audit_entry" + where).params(params)
                .query(Long.class).single();
        params.put("limit", size);
        params.put("offset", (long) page * size);
        List<Entry> items = new ArrayList<>(jdbc.sql("""
                SELECT id, at, actor_id, actor_name, action, record_type, record_id, before::text AS before_json,
                    after::text AS after_json, reason, ip
                FROM platform.audit_entry""" + where + " ORDER BY at DESC, id DESC LIMIT :limit OFFSET :offset")
                .params(params)
                .query((rs, n) -> new Entry(rs.getObject("id", UUID.class),
                        rs.getObject("at", OffsetDateTime.class), rs.getObject("actor_id", UUID.class),
                        rs.getString("actor_name"), rs.getString("action"), rs.getString("record_type"),
                        rs.getString("record_id"), fromJson(rs.getString("before_json")),
                        fromJson(rs.getString("after_json")), rs.getString("reason"), rs.getString("ip")))
                .list());
        return new Page(items, total);
    }

    private String toJson(Map<String, Object> values) {
        return values == null ? null : json.writeValueAsString(values);
    }

    private Map<String, Object> fromJson(String text) {
        return text == null ? null : json.readValue(text, MAP);
    }

    private static String currentIp() {
        if (RequestContextHolder.getRequestAttributes() instanceof ServletRequestAttributes attributes) {
            HttpServletRequest request = attributes.getRequest();
            return request.getRemoteAddr();
        }
        return null;
    }
}
