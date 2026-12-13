-- ============================================================================
-- Moradak: Migration 017 : Assurance decisions in the audit log (R9B)
-- ----------------------------------------------------------------------------
-- REVIEW-ONLY ARTIFACT. NOT APPLIED to any database. Not executed anywhere.
--
-- WHAT THIS FILE DOES
--   1. Creates sec.log_assurance(...): writes one audit row with the level that
--      was computed, the threshold that was applied, the decision and the
--      non-secret correlation id, using the jsonb the checker returned.
--   2. Revokes it from PUBLIC and grants it to the roles that own the functions
--      which write the audit rows today, read from pg_proc: every function whose
--      definition references sec.log_me. No wrapper calls sec.log_assurance yet,
--      so that is the provable caller set; if it is empty, the stage stops.
--
-- WHY THE DECISION IS PASSED IN, NOT RE-COMPUTED
--   The row must record the threshold as it was at decision time, not as the
--   registry reads later. Re-computing on read would rewrite history.
--
-- DURABILITY LIMIT (stated, not fixed)
--   A denial is returned as a normal function result, so the audit insert
--   commits with the caller's transaction. If a wrapper instead RAISES after
--   logging, the insert rolls back with it. There is no independent channel
--   (no autonomous transaction, no outbox) in this design, so "denied events
--   always survive" remains unproven. This is a known limitation, listed as a
--   decision, not a solved problem.
--
-- PRECONDITIONS: 011, 016 applied.
--
-- ROLLBACK (non-destructive)
--   drop function sec.log_assurance(text, text, text, text, uuid, jsonb);
--   Existing audit rows stay; nothing is deleted.
-- ============================================================================

begin;

create or replace function sec.log_assurance(
  p_op          text,
  p_target_type text,
  p_target_id   text,
  p_decision    text,
  p_correlation uuid,
  p_check       jsonb
)
returns void
language sql
security definer
set search_path to 'pg_catalog', 'public', 'sec'
as $function$
  insert into sec.audit_log(
    staff_id, username, role, clinic_id, op, target_type, target_id,
    assurance_level, required_assurance_level, decision, correlation_id, requirement_key)
  select (nullif(current_setting('app.staff', true),''))::uuid,
         st.username, st.role, st.clinic_id,
         p_op, p_target_type, p_target_id,
         p_check->>'level', p_check->>'required', p_decision, p_correlation, p_op
    from public.staff st
   where st.id = (nullif(current_setting('app.staff', true),''))::uuid
  $function$;

revoke all on function sec.log_assurance(text, text, text, text, uuid, jsonb) from public;
revoke all on function sec.log_assurance(text, text, text, text, uuid, jsonb) from anon;
revoke all on function sec.log_assurance(text, text, text, text, uuid, jsonb) from authenticated;
revoke all on function sec.log_assurance(text, text, text, text, uuid, jsonb) from service_role;

do $$
declare
  r record;
  n integer := 0;
begin
  for r in
    select distinct pg_get_userbyid(p.proowner) as owner
      from pg_proc p
      join pg_namespace nsp on nsp.oid = p.pronamespace
     where nsp.nspname in ('public','sec')
       and p.proname not in ('log_me','log_assurance')
       and pg_get_functiondef(p.oid) ilike '%log_me%'
  loop
    execute format('grant execute on function sec.log_assurance(text, text, text, text, uuid, jsonb) to %I', r.owner);
    n := n + 1;
  end loop;
  if n = 0 then
    raise exception 'no existing log_me call site found: caller unproven, stage stopped';
  end if;
end $$;

commit;

-- ============================================================================
-- END OF FILE. Nothing above was executed.
-- The wrapper call sites use the jsonb the checker already returned:
--   v := sec.require_assurance('clinic.add', p_token);
--   perform sec.log_assurance('clinic.add','clinic',<id>,case when coalesce((v->>'ok')::boolean,false) then 'allowed' else 'denied_missing_assurance' end,
--                             (v->>'correlation_id')::uuid, v);
-- ============================================================================
