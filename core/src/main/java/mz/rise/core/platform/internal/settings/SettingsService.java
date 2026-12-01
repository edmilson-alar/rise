package mz.rise.core.platform.internal.settings;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import mz.rise.core.platform.api.AuditLog;
import mz.rise.core.platform.api.AuditRecord;
import mz.rise.core.platform.api.ErrorCode;
import mz.rise.core.platform.api.Ids;
import mz.rise.core.platform.api.RiseException;
import mz.rise.core.platform.api.SettingKey;
import mz.rise.core.platform.api.Settings;
import mz.rise.core.platform.api.security.CallerScope;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Reads settings (stored value, or the registry default) through a cache of at most 30 s,
 * and changes them with a reason, optimistic version check, history and an audit entry.
 */
@Service
public class SettingsService implements Settings {

    /** Current state of one setting as shown in Rise Admin. */
    public record SettingState(SettingKey key, String value, long version, OffsetDateTime changedAt,
            String changedBy) {
    }

    /** One past change, newest first. */
    public record HistoryEntry(String value, String previousValue, String reason, OffsetDateTime changedAt,
            String changedBy) {
    }

    private record Row(String value, long version, OffsetDateTime changedAt, String changedBy) {
    }

    private record Snapshot(Map<String, Row> rows, Instant loadedAt) {
    }

    private final JdbcClient jdbc;
    private final AuditLog audit;
    private final Clock clock;
    private final Duration cacheTtl;
    private volatile Snapshot snapshot;

    public SettingsService(JdbcClient jdbc, AuditLog audit, Clock clock,
            @Value("${rise.settings.cache-ttl:30s}") Duration cacheTtl) {
        this.jdbc = jdbc;
        this.audit = audit;
        this.clock = clock;
        this.cacheTtl = cacheTtl;
    }

    @Override
    public String value(SettingKey key) {
        Row row = rows().get(key.key());
        return row != null ? row.value() : key.defaultValue();
    }

    public List<SettingState> all() {
        Map<String, Row> rows = rows();
        return Arrays.stream(SettingKey.values()).map(k -> state(k, rows.get(k.key()))).toList();
    }

    public SettingState state(SettingKey key) {
        return state(key, rows().get(key.key()));
    }

    public SettingKey require(String key) {
        return SettingKey.find(key).orElseThrow(() -> RiseException.of(ErrorCode.NOT_FOUND));
    }

    @Transactional
    public SettingState change(String keyName, String rawValue, String reason, long expectedVersion,
            CallerScope caller) {
        SettingKey key = require(keyName);
        String value = SettingValidator.normalise(key, rawValue);
        Optional<Row> current = load(key);
        long currentVersion = current.map(Row::version).orElse(0L);
        if (currentVersion != expectedVersion) {
            throw RiseException.of(ErrorCode.CONFLICT_VERSION);
        }
        String previous = current.map(Row::value).orElse(key.defaultValue());
        OffsetDateTime now = OffsetDateTime.now(clock).withOffsetSameInstant(ZoneOffset.UTC);
        int updated;
        if (current.isEmpty()) {
            updated = jdbc.sql("""
                    INSERT INTO platform.setting (key, value, reason, changed_at, changed_by, changed_by_name,
                        version, created_at, updated_at, created_by, updated_by)
                    VALUES (:key, :value, :reason, :now, :by, :name, 1, :now, :now, :by, :by)
                    ON CONFLICT (key) DO NOTHING""")
                    .param("key", key.key()).param("value", value).param("reason", reason).param("now", now)
                    .param("by", caller.userId()).param("name", caller.displayName())
                    .update();
        } else {
            updated = jdbc.sql("""
                    UPDATE platform.setting SET value = :value, reason = :reason, changed_at = :now,
                        changed_by = :by, changed_by_name = :name, version = version + 1,
                        updated_at = :now, updated_by = :by
                    WHERE key = :key AND version = :version""")
                    .param("key", key.key()).param("value", value).param("reason", reason).param("now", now)
                    .param("by", caller.userId()).param("name", caller.displayName())
                    .param("version", expectedVersion)
                    .update();
        }
        if (updated != 1) {
            throw RiseException.of(ErrorCode.CONFLICT_VERSION);
        }
        jdbc.sql("""
                INSERT INTO platform.setting_history (id, key, value, previous_value, reason, changed_at,
                    changed_by, changed_by_name)
                VALUES (:id, :key, :value, :previous, :reason, :now, :by, :name)""")
                .param("id", Ids.newId()).param("key", key.key()).param("value", value)
                .param("previous", previous).param("reason", reason).param("now", now)
                .param("by", caller.userId()).param("name", caller.displayName())
                .update();
        audit.record(AuditRecord.by(caller, "setting.changed", "setting", key.key(),
                Map.of("value", previous), Map.of("value", value), reason));
        invalidate();
        return new SettingState(key, value, currentVersion + 1, now, caller.displayName());
    }

    public List<HistoryEntry> history(String keyName) {
        SettingKey key = require(keyName);
        return jdbc.sql("""
                SELECT value, previous_value, reason, changed_at, changed_by_name
                FROM platform.setting_history WHERE key = :key ORDER BY changed_at DESC, id DESC""")
                .param("key", key.key())
                .query((rs, n) -> new HistoryEntry(rs.getString("value"), rs.getString("previous_value"),
                        rs.getString("reason"), rs.getObject("changed_at", OffsetDateTime.class),
                        rs.getString("changed_by_name")))
                .list();
    }

    /** Drops the cache so the next read loads fresh values (after a change on this instance). */
    public void invalidate() {
        snapshot = null;
    }

    private SettingState state(SettingKey key, Row row) {
        if (row == null) {
            return new SettingState(key, key.defaultValue(), 0, null, null);
        }
        return new SettingState(key, row.value(), row.version(), row.changedAt(), row.changedBy());
    }

    private Optional<Row> load(SettingKey key) {
        return jdbc.sql("""
                SELECT value, version, changed_at, changed_by_name FROM platform.setting
                WHERE key = :key FOR UPDATE""")
                .param("key", key.key())
                .query((rs, n) -> new Row(rs.getString("value"), rs.getLong("version"),
                        rs.getObject("changed_at", OffsetDateTime.class), rs.getString("changed_by_name")))
                .optional();
    }

    private Map<String, Row> rows() {
        Snapshot current = snapshot;
        Instant now = clock.instant();
        if (current == null || current.loadedAt().plus(cacheTtl).isBefore(now)) {
            Map<String, Row> rows = new HashMap<>();
            jdbc.sql("SELECT key, value, version, changed_at, changed_by_name FROM platform.setting")
                    .query(rs -> {
                        rows.put(rs.getString("key"), new Row(rs.getString("value"), rs.getLong("version"),
                                rs.getObject("changed_at", OffsetDateTime.class), rs.getString("changed_by_name")));
                    });
            current = new Snapshot(Map.copyOf(rows), now);
            snapshot = current;
        }
        return current.rows();
    }
}
