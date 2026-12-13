-- ============================================================================
-- Moradak: Migration 016 : The assurance checker (design item R3, part b)
-- ----------------------------------------------------------------------------
-- REVIEW-ONLY ARTIFACT. NOT APPLIED to any database. Not executed anywhere.
--
-- WHAT THIS FILE DOES
--   1. Creates sec.require_assurance(operation, token) -> jsonb, owned by
--      mrdk_assurance_checker, SECURITY DEFINER, fixed search_path.
--   2. Revokes EXECUTE from PUBLIC, anon, authenticated and service_role, and
--      grants it only to the roles that own the functions which actually call
--      the checker, read from pg_proc. The reference wrapper is rewritten
--      BEFORE the grant so the caller set is derivable inside this transaction;
--      if nothing references the checker, the stage stops.
--   3. Shows the exact wiring pattern in one reference wrapper (admin_add_staff)
--      and lists the wrappers that need the same block.
--
-- THE CONTRACT
--   Input:  a logical operation key from sec.assurance_requirements, and the
--           caller's session token.
--   Output: jsonb { ok, level, required, scope, auth_method, correlation_id,
--                   reason }
--   Fail-closed: no session, no registry row, no recorded assurance, a lower
--   level than required, or a second factor older than 15 minutes all return
--   ok = false with a reason. Nothing is allowed by default.
--
-- WHY THE TOKEN AND NOT A LEVEL ARGUMENT
--   A level passed as an argument is a level the caller can lie about. The
--   checker resolves the session itself, from the token hash, so the level it
--   compares is the level the database recorded at sign-in.
--
-- WHY search_path IS pg_catalog, sec
--   pg_catalog first blocks shadowing of built-ins; sec is the only other
--   schema and every object inside the body is schema-qualified anyway.
--
-- D10 FRESHNESS
--   15 minutes is applied to every AL2 operation in this file. Narrowing it to
--   platform-scope operations only needs a registry column that does not exist
--   yet, so it is listed as a decision, not implemented here.
--
-- PRECONDITIONS
--   * 015 applied.
--   * Preflight recorded the md5 of admin_add_staff; if it differs from the
--     saved export, regenerate the wrapper block from the live definition.
--
-- FUNCTIONS TOUCHED
--   REPLACE  public.admin_add_staff(text,text,text,text,text,uuid)
--   CREATE   sec.require_assurance(text,text)
--
-- WHAT THIS FILE DOES NOT DO
--   It does not wire every wrapper. The reference wrapper is complete and
--   reviewable; the remaining wrappers are generated at execution time from the
--   live definitions (see the note at the end) so that no live-only change is
--   reverted by a hand-copied body.
--
-- ROLLBACK (non-destructive)
--   Restore admin_add_staff from sec.migration_def_snapshot where migration = '016', then
--     drop function sec.require_assurance(text,text);
--   Enforcement stops, the registry and the audit columns stay, no data is lost.
-- ============================================================================

begin;
-- Drift gate and capture for the one function this file replaces.
-- v_expected comes from preflight check 8, concatenated in the array order.
do $$
declare
  v_expected constant text := 'FILL_FROM_PREFLIGHT_016';
  v_actual   text;
  v_missing  integer;
  v_sigs     text[] := array['public.admin_add_staff(text,text,text,text,text,uuid)'];
begin
  select count(*) into v_missing from unnest(v_sigs) s where to_regprocedure(s) is null;
  if v_missing != 0 then
    raise exception '% function(s) this file replaces are missing: stop', v_missing;
  end if;

  select md5(string_agg(pg_get_functiondef(to_regprocedure(s)), E'\n' order by s))
    into v_actual from unnest(v_sigs) s;

  if v_expected = 'FILL_FROM_PREFLIGHT_016' then
    raise exception 'expected definition hash not filled in from preflight: stop';
  end if;
  if v_actual is distinct from v_expected then
    raise exception 'definition drift since preflight (expected %, actual %): stop', v_expected, v_actual;
  end if;

  insert into sec.migration_def_snapshot(migration, object_sig, definition)
  select '016', s, pg_get_functiondef(to_regprocedure(s)) from unnest(v_sigs) s;
end $$;


create or replace function sec.require_assurance(
  p_operation text,
  p_token     text
)
returns jsonb
language plpgsql
security definer
set search_path to 'pg_catalog', 'sec'
as $function$
declare
  c_freshness constant interval := interval '15 minutes';
  v_hash    text;
  v_level   text;
  v_assured timestamptz;
  v_method  text;
  v_corr    uuid;
  v_req     text;
  v_scope   text;
begin
  v_hash := encode(extensions.digest(coalesce(p_token,''),'sha256'),'hex');

  select a.assurance_level, a.assured_at, a.auth_method, a.correlation_id
    into v_level, v_assured, v_method, v_corr
    from sec.v_session_assurance a
   where a.token_hash = v_hash
     and a.revoked_at is null
     and a.expires_at > now();

  if not found then
    return jsonb_build_object('ok', false, 'reason', 'no_session', 'operation', p_operation);
  end if;

  select r.min_level, r.scope
    into v_req, v_scope
    from sec.assurance_requirements r
   where r.operation = p_operation;

  if not found then
    return jsonb_build_object('ok', false, 'reason', 'unregistered_operation',
                              'operation', p_operation, 'correlation_id', v_corr);
  end if;

  if v_level is null then
    return jsonb_build_object('ok', false, 'reason', 'no_assurance',
                              'required', v_req, 'correlation_id', v_corr);
  end if;

  if v_req = 'AL2' and v_level <> 'AL2' then
    return jsonb_build_object('ok', false, 'reason', 'insufficient_assurance',
                              'level', v_level, 'required', v_req, 'correlation_id', v_corr);
  end if;

  if v_req = 'AL2' and (v_assured is null or v_assured < now() - c_freshness) then
    return jsonb_build_object('ok', false, 'reason', 'stale_second_factor',
                              'required', v_req, 'correlation_id', v_corr);
  end if;

  return jsonb_build_object('ok', true, 'level', v_level, 'required', v_req,
                            'scope', v_scope, 'auth_method', v_method,
                            'correlation_id', v_corr);
end $function$;

alter function sec.require_assurance(text, text) owner to mrdk_assurance_checker;

revoke all on function sec.require_assurance(text, text) from public;
revoke all on function sec.require_assurance(text, text) from anon;
revoke all on function sec.require_assurance(text, text) from authenticated;
revoke all on function sec.require_assurance(text, text) from service_role;

-- ---------------------------------------------------------------------------
-- Reference wiring: admin_add_staff (operation key staff.add, AL2).
-- The only additions are the declare, the check and the denial branch.
-- ---------------------------------------------------------------------------
create or replace function public.admin_add_staff(p_token text, p_user text, p_pw text, p_name text, p_role text, p_clinic uuid)
returns json
language plpgsql
security definer
set search_path to 'public', 'extensions', 'pg_temp'
as $function$
declare me staff; v jsonb;
begin
  me := _me(p_token); if me.id is null or me.role<>'super' then return json_build_object('ok',false,'error','auth'); end if;
  v := sec.require_assurance('staff.add', p_token);
  if not coalesce((v->>'ok')::boolean, false) then
    perform sec.log_me(me,'denied_assurance','staff',me.id::text,null,
                       jsonb_build_object('operation','staff.add','reason',v->>'reason'));
    return json_build_object('ok',false,'error','assurance','reason',v->>'reason');
  end if;
  if p_role not in ('doctor','secretary') or length(coalesce(p_pw,''))<10 or length(btrim(coalesce(p_user,'')))<3 then return json_build_object('ok',false,'error','input'); end if;
  insert into staff(username,name,role,clinic_id,pw_hash) values(lower(btrim(p_user)),p_name,p_role,p_clinic,crypt(p_pw,gen_salt('bf')));
  perform sec.log_me(me,'add_staff','staff',lower(btrim(p_user)),null,jsonb_build_object('assurance',v->>'level'));
  return json_build_object('ok',true);
exception when unique_violation then return json_build_object('ok',false,'error','exists');
end $function$;

do $$
declare
  r record;
  n integer := 0;
begin
  -- The caller set is derived, not assumed: every function in public or sec
  -- whose own definition references sec.require_assurance. At this point in the
  -- file that is the reference wrapper rewritten above. If nothing references
  -- the checker, the caller is unproven and the stage stops instead of granting
  -- EXECUTE to a guessed role.
  for r in
    select distinct pg_get_userbyid(p.proowner) as owner
      from pg_proc p
      join pg_namespace nsp on nsp.oid = p.pronamespace
     where nsp.nspname in ('public','sec')
       and p.proname != 'require_assurance'
       and pg_get_functiondef(p.oid) ilike '%require_assurance%'
  loop
    execute format('grant execute on function sec.require_assurance(text, text) to %I', r.owner);
    raise notice 'checker EXECUTE granted to calling function owner: %', r.owner;
    n := n + 1;
  end loop;

  if n = 0 then
    raise exception 'no function references sec.require_assurance: caller unproven, stage stopped';
  end if;
end $$;

commit;

-- ============================================================================
-- END OF FILE. Nothing above was executed.
--
-- WRAPPERS STILL TO WIRE (generated at execution time, one migration each)
--   staff.password.change_self  admin_set_pw            (AL1, self)
--   clinic.add                  admin_add_clinic        (AL2)
--   branch.add                  admin_add_branch        (AL2)
--   clinic.update               policy path, R4          (AL2)
--   clinic.toggle_listed        admin_toggle_clinic     (AL2)
--   clinic.photo.set            admin_set_photo         (AL2)
--   staff.patients.read         admin_patients          (AL2)
--   booking.delete              admin_delete            (AL2)
--   clinic.export               admin_export            (AL2)
--   platform.export_all         export_all              (AL2, + secret, R7)
--   audit.log.read              admin_audit             (AL2)
--   staff.password.bootstrap    admin_first_pw          (AL2, R6)
--   The three registry rows with is_observed = false have no function to wire.
-- ============================================================================
