-- Platform module (Sprint 2, S2-07): configurable settings with history, and the audit log.
-- Setting definitions (label, type, range, default) live in code; only changed values are stored.

CREATE TABLE platform.setting (
    key             text        PRIMARY KEY,
    value           text        NOT NULL,
    reason          text        NOT NULL,
    changed_at      timestamptz NOT NULL DEFAULT now(),
    changed_by      uuid,
    changed_by_name text,
    version         bigint      NOT NULL DEFAULT 0,
    created_at      timestamptz NOT NULL DEFAULT now(),
    updated_at      timestamptz NOT NULL DEFAULT now(),
    created_by      uuid,
    updated_by      uuid
);

CREATE TABLE platform.setting_history (
    id              uuid        PRIMARY KEY,
    key             text        NOT NULL,
    value           text        NOT NULL,
    previous_value  text,
    reason          text        NOT NULL,
    changed_at      timestamptz NOT NULL DEFAULT now(),
    changed_by      uuid,
    changed_by_name text
);

CREATE INDEX setting_history_key_ix ON platform.setting_history (key, changed_at DESC);

-- Audit log of sensitive actions (ADM-3). Insert-only: the trigger below refuses changes.
CREATE TABLE platform.audit_entry (
    id          uuid        PRIMARY KEY,
    at          timestamptz NOT NULL DEFAULT now(),
    actor_id    uuid,
    actor_name  text        NOT NULL,
    action      text        NOT NULL,
    record_type text        NOT NULL,
    record_id   text,
    before      jsonb,
    after       jsonb,
    reason      text,
    ip          text
);

CREATE INDEX audit_entry_at_ix ON platform.audit_entry (at DESC);
CREATE INDEX audit_entry_record_ix ON platform.audit_entry (record_type, record_id);
CREATE INDEX audit_entry_actor_ix ON platform.audit_entry (actor_id);

CREATE FUNCTION platform.audit_entry_refuse_change() RETURNS trigger
    LANGUAGE plpgsql AS
$$
BEGIN
    RAISE EXCEPTION 'audit entries cannot be changed or deleted (ADM-3)';
END;
$$;

CREATE TRIGGER audit_entry_no_update_delete
    BEFORE UPDATE OR DELETE ON platform.audit_entry
    FOR EACH ROW EXECUTE FUNCTION platform.audit_entry_refuse_change();

CREATE TRIGGER audit_entry_no_truncate
    BEFORE TRUNCATE ON platform.audit_entry
    FOR EACH STATEMENT EXECUTE FUNCTION platform.audit_entry_refuse_change();
