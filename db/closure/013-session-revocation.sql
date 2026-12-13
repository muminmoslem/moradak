-- ============================================================================
-- Moradak: Migration 013 : Session revocation (design item R8)
-- ----------------------------------------------------------------------------
-- REVIEW-ONLY ARTIFACT. NOT APPLIED to any database. Not executed anywhere.
--
-- WHY THIS COMES BEFORE R2
--   D8 orders R8 before R2: revocation must work before the session format
--   changes, otherwise a bad mint cannot be undone.
--
-- WHAT THIS FILE DOES
--   1. Adds revoked_at, revocation_reason and epoch to public.sessions.
--   2. Adds sessions_epoch and disabled_at to public.staff. The counter is one
--      revocation epoch per staff member; disabled_at is the disabled state the
--      enforcement point must honour.
--   3. Creates sec.revoke_sessions(...): row-level revocation plus, when the
--      whole staff account is being revoked, an epoch bump that also defeats a
--      session minted concurrently with the revocation.
--   4. Rewrites public._me so a revoked, expired or stale-epoch session is not
--      accepted. This is the single enforcement point every admin wrapper uses.
--   5. Wires revocation into the two existing paths that must revoke:
--      admin_set_pw (all other sessions) and admin_2fa_reset (all sessions).
--
-- FUNCTIONS TOUCHED
--   REPLACE  public._me(text)
--   REPLACE  public.admin_set_pw(text,text,text)
--   REPLACE  public.admin_2fa_reset(text,text)
--   CREATE   sec.revoke_sessions(uuid,text,text)
--   CREATE   sec.migration_def_snapshot (package support table)
--
-- WHAT THIS FILE DOES NOT DO
--   No change to any patient path, no change to the booking path, no change to
--   any policy, no new grant to an application role.
--
-- BEHAVIOUR CHANGE TO EXPECT
--   After this migration a session row that is revoked or epoch-stale stops
--   working immediately. Sessions issued before the migration carry epoch 0 and
--   staff.sessions_epoch is 0, so they stay valid, and every staff row has
--   disabled_at = NULL, so nobody is locked out by the new check.
--   admin_2fa_reset no longer DELETEs session rows; it revokes them, so the
--   audit trail of issued sessions survives.
--   Adding a column to staff changes the composite type that functions such as
--   _me return. Consumers see one additional field; nothing is removed.
--
-- THE DISABLED STATE
--   _me now refuses a staff row whose disabled_at is set, in addition to the
--   revoked/expired/epoch checks. Nothing in this file sets disabled_at, and
--   nothing in the saved export sets it either: the staff table had no such
--   column before this migration. So the enforcement point exists and is
--   inert until a reviewed writer sets the value. That is deliberate: the check
--   must be in place before any writer can be trusted to flip it.
--
-- NOT WIRED, AND WHY
--   staff.disable and staff.update have no implementing function in the saved
--   export, so there is nothing to hook. admin_set_staff_status exists in the
--   live catalog but not in the export. It is NOT assumed safe and NOT wired
--   here: its live definition must be read first (preflight check 9 records its
--   hash), because it may disable staff by a different mechanism, such as a
--   far-future lockout or a delete, and wiring it blind could either leave
--   sessions live or revoke the wrong thing.
--
-- ROLLBACK (non-destructive)
--   Drop the new columns and restore _me, admin_set_pw and admin_2fa_reset
--   from sec.migration_def_snapshot where migration = '013'. The snapshot is
--   taken inside this transaction, so it is the deployed body, not an export. Revoked rows keep their timestamps but
--   nothing reads them. No data is deleted.
-- ============================================================================

begin;
-- ---------------------------------------------------------------------------
-- Package support: live definition snapshot.
-- Every migration in this package that REPLACES a function records the live
-- definition it is replacing, inside the same transaction, before the
-- replacement. Rollback restores from this table, never from an exported file
-- that may be older than the deployed schema.
-- Dropping this table is safe once the package is fully applied and a verified
-- backup exists.
-- ---------------------------------------------------------------------------
create table if not exists sec.migration_def_snapshot (
  id          bigserial primary key,
  migration   text not null,
  object_sig  text not null,
  captured_at timestamp with time zone not null default now(),
  definition  text not null
);

revoke all on sec.migration_def_snapshot from public;
revoke all on sec.migration_def_snapshot from anon;
revoke all on sec.migration_def_snapshot from authenticated;
revoke all on sec.migration_def_snapshot from service_role;

-- Drift gate and capture for the three functions this file replaces.
-- v_expected is filled from preflight check 8 (the three hashes for file 013,
-- concatenated in the order below). An unfilled sentinel stops the file: the
-- package refuses to replace a body it was not written against.
do $$
declare
  v_expected constant text := 'FILL_FROM_PREFLIGHT_013';
  v_actual   text;
  v_missing  integer;
begin
  select count(*) into v_missing
    from (values ('public._me(text)'),
                 ('public.admin_set_pw(text,text,text)'),
                 ('public.admin_2fa_reset(text,text)')) t(sig)
   where to_regprocedure(t.sig) is null;
  if v_missing != 0 then
    raise exception '% function(s) this file replaces are missing: stop', v_missing;
  end if;

  select md5(string_agg(pg_get_functiondef(to_regprocedure(t.sig)), E'\n' order by t.sig))
    into v_actual
    from (values ('public._me(text)'),
                 ('public.admin_set_pw(text,text,text)'),
                 ('public.admin_2fa_reset(text,text)')) t(sig);

  if v_expected = 'FILL_FROM_PREFLIGHT_013' then
    raise exception 'expected definition hash not filled in from preflight: stop';
  end if;
  if v_actual is distinct from v_expected then
    raise exception 'definition drift since preflight (expected %, actual %): stop', v_expected, v_actual;
  end if;

  insert into sec.migration_def_snapshot(migration, object_sig, definition)
  select '013', t.sig, pg_get_functiondef(to_regprocedure(t.sig))
    from (values ('public._me(text)'),
                 ('public.admin_set_pw(text,text,text)'),
                 ('public.admin_2fa_reset(text,text)')) t(sig);
end $$;


alter table public.sessions
  add column if not exists revoked_at        timestamp with time zone,
  add column if not exists revocation_reason text,
  add column if not exists epoch             integer not null default 0;

alter table public.staff
  add column if not exists sessions_epoch integer not null default 0,
  add column if not exists disabled_at    timestamp with time zone;

comment on column public.staff.disabled_at is
  'Set when a staff account is disabled. _me refuses a disabled staff row. No writer sets this value yet; the wiring waits for a reviewed definition of the disabling function.';

-- ---------------------------------------------------------------------------
-- Revocation helper. Owned by the executing role (postgres).
-- p_keep_token: the caller's own token, kept valid (password change).
--              When it is NULL every session of that staff member is revoked
--              and the epoch is bumped, which also invalidates any session
--              minted between the read and the update.
-- ---------------------------------------------------------------------------
create or replace function sec.revoke_sessions(
  p_staff      uuid,
  p_reason     text,
  p_keep_token text default null
)
returns integer
language plpgsql
security definer
set search_path to 'pg_catalog', 'public', 'extensions', 'sec'
as $function$
declare
  n integer;
  v_keep text;
begin
  v_keep := case when p_keep_token is null then null
                 else encode(extensions.digest(coalesce(p_keep_token,''),'sha256'),'hex') end;

  update public.sessions s
     set revoked_at = now(),
         revocation_reason = p_reason
   where s.staff_id = p_staff
     and s.revoked_at is null
     and (v_keep is null or s.token_hash <> v_keep);
  get diagnostics n = row_count;

  if v_keep is null then
    update public.staff st
       set sessions_epoch = st.sessions_epoch + 1
     where st.id = p_staff;
  end if;

  return n;
end $function$;

revoke all on function sec.revoke_sessions(uuid, text, text) from public;

-- ---------------------------------------------------------------------------
-- The single enforcement point used by every admin wrapper.
-- Only the WHERE clause changes relative to the saved definition.
-- ---------------------------------------------------------------------------
create or replace function public._me(p_token text)
returns staff
language plpgsql
security definer
set search_path to 'public', 'extensions', 'pg_temp'
as $function$
declare r public.staff; begin
 select st.* into r from sessions s join staff st on st.id=s.staff_id
  where s.token_hash=encode(digest(coalesce(p_token,''),'sha256'),'hex')
    and s.expires_at>now()
    and s.revoked_at is null
    and s.epoch=st.sessions_epoch
    and st.disabled_at is null;
 if r.id is not null then perform set_config('app.staff', r.id::text, true); end if; return r; end $function$;

-- ---------------------------------------------------------------------------
-- admin_set_pw: a password change revokes every OTHER session of that staff.
-- The caller's own session is kept (D3/D4 spirit: no silent lockout of the
-- person who just proved the old password).
-- ---------------------------------------------------------------------------
create or replace function public.admin_set_pw(p_token text, p_old text, p_new text)
returns json
language plpgsql
security definer
set search_path to 'public', 'extensions', 'pg_temp'
as $function$
declare me staff;
begin
  me := _me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
  if crypt(coalesce(p_old,''),me.pw_hash)<>me.pw_hash then perform pg_sleep(1.5); return json_build_object('ok',false,'error','auth'); end if;
  if length(coalesce(p_new,''))<10 then return json_build_object('ok',false,'error','short'); end if;
  update staff set pw_hash=crypt(p_new,gen_salt('bf')) where id=me.id;
  perform sec.revoke_sessions(me.id,'password_change',p_token);
  perform sec.log_me(me,'change_password','staff',me.id::text,null,null);
  return json_build_object('ok',true);
end $function$;

-- ---------------------------------------------------------------------------
-- admin_2fa_reset: revoke every session of the target instead of deleting the
-- rows. Same effective lockout, and the session history is kept.
-- ---------------------------------------------------------------------------
create or replace function public.admin_2fa_reset(p_token text, p_username text)
returns json
language plpgsql
security definer
set search_path to 'public', 'sec', 'extensions', 'pg_temp'
as $function$
declare me staff; t staff; begin me:=_me(p_token); if me.id is null or me.role<>'super' then return json_build_object('ok',false,'error','auth'); end if;
 select * into t from staff where username=lower(btrim(coalesce(p_username,''))); if t.id is null then return json_build_object('ok',false,'error','notfound'); end if;
 update staff set totp_secret=null,totp_pending=null,totp_on=false,totp_last=0,rec_codes='{}' where id=t.id;
 perform sec.revoke_sessions(t.id,'2fa_reset',null);
 perform sec.log_me(me,'reset_2fa','staff',t.id::text,null,null); return json_build_object('ok',true); end $function$;

commit;

-- ============================================================================
-- END OF FILE. Nothing above was executed.
-- ============================================================================
