-- Staging test data (only loaded when RISE_SEED_STAGING=true). Never used in production.
-- Two merchant users so the merchant app and Merchant Portal can be tried on staging:
--   merchant owner  +258840000001
--   store staff     +258840000002 (one store)
-- The merchant and store ids are fixed fake uuids, used until Sprint 3 creates real
-- merchants and stores in the partners module. Sign in with the phone number and read the
-- code from the core log (FAKE-CODE line).

INSERT INTO identity.app_user (id, phone, first_name, last_name, language, status)
VALUES ('01938000-0000-7000-8000-000000000101', '+258840000001', 'Teste', 'Dono', 'pt', 'active'),
       ('01938000-0000-7000-8000-000000000102', '+258840000002', 'Teste', 'Balcao', 'pt', 'active')
ON CONFLICT (id) DO NOTHING;

-- merchant 01938000-0000-7000-8000-00000000a001, store 01938000-0000-7000-8000-00000000b001
INSERT INTO identity.role_assignment (id, user_id, role, merchant_id)
VALUES ('01938000-0000-7000-8000-000000000201', '01938000-0000-7000-8000-000000000101', 'merchant-owner',
        '01938000-0000-7000-8000-00000000a001'),
       ('01938000-0000-7000-8000-000000000202', '01938000-0000-7000-8000-000000000102', 'store-staff',
        '01938000-0000-7000-8000-00000000a001')
ON CONFLICT (id) DO NOTHING;

INSERT INTO identity.role_assignment_store (role_assignment_id, store_id)
VALUES ('01938000-0000-7000-8000-000000000202', '01938000-0000-7000-8000-00000000b001')
ON CONFLICT DO NOTHING;
