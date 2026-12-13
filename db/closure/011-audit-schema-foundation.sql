-- ============================================================================
-- Moradak: Migration 011 : Audit Schema Foundation  (design item R9A)
-- ----------------------------------------------------------------------------
-- Phase 1 preparation. REVIEW-ONLY ARTIFACT.
-- NOT APPLIED to any database. Not executed against any server.
--
-- Scope of this file: additive, nullable columns on sec.audit_log only.
-- No logger activation, no trigger, no function change, no index, no grant,
-- no revoke, no policy, no backfill, no data change.
--
-- Design reference: Moradak Assurance Design (approved D1-D10), section 4 (R9).
-- ============================================================================

begin;

alter table sec.audit_log
  add column assurance_level           text,
  add column auth_method               text,
  add column authenticated_at          timestamp with time zone,
  add column assured_at                timestamp with time zone,
  add column correlation_id            uuid,
  add column requirement_key           text,
  add column required_assurance_level  text,
  add column decision                  text;

alter table sec.audit_log
  add constraint audit_log_assurance_level_chk
    check (assurance_level is null or assurance_level in ('AL1', 'AL2')),
  add constraint audit_log_required_assurance_level_chk
    check (required_assurance_level is null or required_assurance_level in ('AL1', 'AL2')),
  add constraint audit_log_auth_method_chk
    check (auth_method is null or auth_method in
      ('password', 'password_totp', 'password_recovery', 'supabase_password', 'supabase_totp')),
  add constraint audit_log_decision_chk
    check (decision is null or decision in
      ('allowed', 'denied_missing_assurance', 'denied_missing_permission'));

comment on column sec.audit_log.assurance_level is
  'Assurance level the server computed for the acting session at the time of the operation. NULL on rows written before this foundation existed.';

comment on column sec.audit_log.required_assurance_level is
  'The threshold that was applied when the decision was made, stored as its own value. It is deliberately not inferred from requirement_key later, because the registry can change after the fact and would then rewrite history.';

comment on column sec.audit_log.auth_method is
  'How the acting identity authenticated, from a fixed enumeration. Never a credential, token, secret or any digest of one.';

comment on column sec.audit_log.authenticated_at is
  'When the primary authentication happened. Distinct from assured_at.';

comment on column sec.audit_log.assured_at is
  'When the second factor was verified. Distinct from authenticated_at; freshness is evaluated against this value.';

comment on column sec.audit_log.correlation_id is
  'Non-secret random identifier that links the events of one session. It is not derived from any session credential and cannot be used as one.';

comment on column sec.audit_log.requirement_key is
  'The logical operation key that was checked, matching sec.assurance_requirements.operation. Not a function name.';

comment on column sec.audit_log.decision is
  'Outcome of the assurance check for this operation: allowed, or denied for missing assurance or missing permission.';

commit;

-- ============================================================================
-- END OF FILE. Nothing above was executed.
-- Columns are nullable and default-less: no table rewrite, no backfill.
-- Rollback is described in the review report.
-- ============================================================================
