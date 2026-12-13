-- ============================================================================
-- Moradak: Migration 014 : Unified session assurance (design item R2)
-- ----------------------------------------------------------------------------
-- REVIEW-ONLY ARTIFACT. NOT APPLIED to any database. Not executed anywhere.
--
-- WHAT THIS FILE DOES
--   1. Adds the assurance columns to public.sessions: level, method, primary
--      authentication time, second-factor time, correlation id.
--   2. Rewrites the ONLY two places that mint a staff session so both write the
--      same fields from the same rules:
--        public.admin_login       (password, optional TOTP / recovery code)
--        public.admin_login_auth  (Supabase Auth session, aal from the JWT)
--   3. Adds constraints so an out-of-enumeration value cannot be stored.
--
-- FUNCTIONS TOUCHED
--   REPLACE  public.admin_login(text,text,text)
--   REPLACE  public.admin_login_auth()
--
-- WHAT THIS FILE DOES NOT DO
--   No enforcement. Nothing reads the new columns yet: that is R3. After this
--   migration the assurance of a session is recorded, not required.
--   No change to _me, no policy, no grant to any application role.
--
-- DESIGN RULES APPLIED
--   D1  any documented second factor counts as AL2, and the method is recorded
--   D2  a staff session without a second factor is issued as AL1, never refused
--   D9  bootstrap stays an AL2 administrative action (enforced in R6)
--   D10 freshness is a separate 15-minute rule, enforced by the checker (R3)
--
-- COLUMNS ARE NULLABLE WITH NO DEFAULT, ON PURPOSE
--   A session issued before this migration has no recorded assurance, and the
--   checker treats "no recorded assurance" as no assurance. The consequence is
--   explicit: after this migration every staff member signs in once more.
--   Schedule it in a low-traffic window and tell the staff beforehand.
--
-- PRECONDITIONS
--   * Migration 013 applied (epoch column exists).
--   * The deployed definitions of admin_login and admin_login_auth match the
--     saved export. Preflight records their md5; if either differs, STOP and
--     regenerate this file from the live definition instead of applying it.
--   * auth.jwt() resolves on this project (preflight check 9).
--
-- ROLLBACK (non-destructive)
--   Restore admin_login and admin_login_auth from sec.migration_def_snapshot
--   where migration = '014', then drop the five columns. No session row is deleted and no
--   staff account is touched; staff sign in again, which they already did.
-- ============================================================================

begin;
-- Drift gate and capture for the two functions this file replaces.
-- v_expected comes from preflight check 8, concatenated in the array order.
do $$
declare
  v_expected constant text := 'FILL_FROM_PREFLIGHT_014';
  v_actual   text;
  v_missing  integer;
  v_sigs     text[] := array['public.admin_login(text,text,text)','public.admin_login_auth()'];
begin
  select count(*) into v_missing from unnest(v_sigs) s where to_regprocedure(s) is null;
  if v_missing != 0 then
    raise exception '% function(s) this file replaces are missing: stop', v_missing;
  end if;

  select md5(string_agg(pg_get_functiondef(to_regprocedure(s)), E'\n' order by s))
    into v_actual from unnest(v_sigs) s;

  if v_expected = 'FILL_FROM_PREFLIGHT_014' then
    raise exception 'expected definition hash not filled in from preflight: stop';
  end if;
  if v_actual is distinct from v_expected then
    raise exception 'definition drift since preflight (expected %, actual %): stop', v_expected, v_actual;
  end if;

  insert into sec.migration_def_snapshot(migration, object_sig, definition)
  select '014', s, pg_get_functiondef(to_regprocedure(s)) from unnest(v_sigs) s;
end $$;


alter table public.sessions
  add column if not exists assurance_level  text,
  add column if not exists auth_method      text,
  add column if not exists authenticated_at timestamp with time zone,
  add column if not exists assured_at       timestamp with time zone,
  add column if not exists correlation_id   uuid;

alter table public.sessions
  add constraint sessions_assurance_level_chk
    check (assurance_level is null or assurance_level in ('AL1','AL2')),
  add constraint sessions_auth_method_chk
    check (auth_method is null or auth_method in
      ('password','password_totp','password_recovery','supabase_password','supabase_totp'));

comment on column public.sessions.assurance_level is
  'AL1 = password only, AL2 = a second factor was proved for THIS session. NULL = issued before R2 or not recorded; the checker treats NULL as no assurance.';
comment on column public.sessions.authenticated_at is
  'Primary authentication time. Distinct from assured_at, which is when the second factor was proved.';
comment on column public.sessions.correlation_id is
  'Non-secret random identifier for the session. Not derived from the token and unusable as one.';

-- ---------------------------------------------------------------------------
-- Mint point 1: password login (optionally with TOTP or a recovery code).
-- Body identical to the saved definition except for the insert.
-- ---------------------------------------------------------------------------
create or replace function public.admin_login(p_user text, p_pw text, p_code text DEFAULT NULL::text)
returns json
language plpgsql
security definer
set search_path to 'public', 'sec', 'extensions', 'pg_temp'
as $function$
declare st staff; tok text; m bigint; rc text; used boolean := false; c text := btrim(coalesce(p_code,''));
begin
 select * into st from staff where username=lower(btrim(coalesce(p_user,'')));
 if not found or st.pw_hash is null then perform pg_sleep(1.5); return json_build_object('ok',false,'error','auth'); end if;
 if st.locked_until is not null and st.locked_until>now() then return json_build_object('ok',false,'error','locked'); end if;
 if crypt(coalesce(p_pw,''),st.pw_hash)<>st.pw_hash then
  update staff set locked_until=case when fails+1>=5 then now()+interval '15 minutes' else null end, fails=case when fails+1>=5 then 0 else fails+1 end where id=st.id;
  insert into sec.audit_log(staff_id,username,role,clinic_id,op,target_type,target_id) values(st.id,st.username,st.role,st.clinic_id,case when st.fails+1>=5 then 'login_lockout' else 'login_failed' end,'staff',st.id::text);
  perform pg_sleep(1.5); return json_build_object('ok',false,'error','auth'); end if;
 if st.totp_on then
  if c='' then return json_build_object('ok',false,'error','2fa'); end if;
  m := sec.totp_match(st.totp_secret,c,st.totp_last);
  if m is not null then update staff set totp_last=m where id=st.id; used := true;
  else rc := encode(digest(lower(c),'sha256'),'hex');
   if rc = any(st.rec_codes) then update staff set rec_codes=array_remove(rec_codes,rc) where id=st.id; used := true;
    insert into sec.audit_log(staff_id,username,role,clinic_id,op,target_type,target_id) values(st.id,st.username,st.role,st.clinic_id,'recovery_code_used','staff',st.id::text); end if; end if;
  if not used then
   update staff set locked_until=case when fails+1>=5 then now()+interval '15 minutes' else null end, fails=case when fails+1>=5 then 0 else fails+1 end where id=st.id;
   insert into sec.audit_log(staff_id,username,role,clinic_id,op,target_type,target_id) values(st.id,st.username,st.role,st.clinic_id,'login_2fa_failed','staff',st.id::text);
   perform pg_sleep(1.5); return json_build_object('ok',false,'error','auth'); end if;
 end if;
 update staff set fails=0,locked_until=null where id=st.id; delete from sessions where expires_at<now();
 tok := encode(gen_random_bytes(32),'hex');
 insert into sessions(token_hash,staff_id,expires_at,epoch,assurance_level,auth_method,authenticated_at,assured_at,correlation_id)
 values(encode(digest(tok,'sha256'),'hex'),st.id,now()+interval '12 hours',st.sessions_epoch,
        case when used then 'AL2' else 'AL1' end,
        case when not used then 'password'
             when rc is null then 'password_totp'
             else 'password_recovery' end,
        now(),
        case when used then now() else null end,
        gen_random_uuid());
 insert into sec.audit_log(staff_id,username,role,clinic_id,op,target_type,target_id,after) values(st.id,st.username,st.role,st.clinic_id,'login','staff',st.id::text,jsonb_build_object('twofa',st.totp_on,'assurance',case when used then 'AL2' else 'AL1' end));
 return json_build_object('ok',true,'token',tok,'role',st.role,'name',st.name,'clinic_id',st.clinic_id,'twofa',st.totp_on,'assurance',case when used then 'AL2' else 'AL1' end);
end $function$;

-- ---------------------------------------------------------------------------
-- Mint point 2: Supabase Auth login.
-- Body identical to the saved definition except the assurance read and the
-- insert. The aal value comes from the verified JWT claims, never from the
-- request body: the browser cannot set it.
-- ---------------------------------------------------------------------------
create or replace function public.admin_login_auth()
returns json
language plpgsql
security definer
set search_path TO ''
as $function$
declare uid uuid := (select auth.uid()); st public.staff; m public.memberships; confirmed timestamptz; tok text; expected text; aal text := coalesce((select auth.jwt()->>'aal'),'');
begin
  if uid is null then return json_build_object('ok',false,'error','auth'); end if;
  select u.email_confirmed_at into confirmed from auth.users u where u.id = uid;
  if confirmed is null then return json_build_object('ok',false,'error','unconfirmed'); end if;
  select * into m from public.memberships where auth_user_id = uid and status = 'active' and staff_id is not null limit 1;
  if m.id is null then return json_build_object('ok',false,'error','not_linked'); end if;
  select * into st from public.staff where id = m.staff_id;
  if st.id is null then return json_build_object('ok',false,'error','not_linked'); end if;
  expected := case st.role when 'doctor' then 'owner' when 'super' then 'platform_admin' when 'secretary' then 'secretary' else 'admin' end;
  if m.role is distinct from expected then return json_build_object('ok',false,'error','role_mismatch'); end if;
  if st.locked_until is not null and st.locked_until > now() then return json_build_object('ok',false,'error','locked'); end if;
  tok := encode(extensions.gen_random_bytes(32),'hex');
  insert into public.sessions(token_hash,staff_id,expires_at,epoch,assurance_level,auth_method,authenticated_at,assured_at,correlation_id)
  values (encode(extensions.digest(tok,'sha256'),'hex'), st.id, now() + interval '12 hours', st.sessions_epoch,
          case when aal = 'aal2' then 'AL2' else 'AL1' end,
          case when aal = 'aal2' then 'supabase_totp' else 'supabase_password' end,
          now(),
          case when aal = 'aal2' then now() else null end,
          gen_random_uuid());
  insert into sec.audit_log(staff_id,username,role,clinic_id,op,target_type,target_id,after)
    values (st.id, st.username, st.role, st.clinic_id, 'login_auth', 'staff', st.id::text,
            jsonb_build_object('via','supabase_auth','aal',aal));
  return json_build_object('ok',true,'token',tok,'role',st.role,'name',st.name,'clinic_id',st.clinic_id,'twofa',coalesce(st.totp_on,false),'assurance',case when aal = 'aal2' then 'AL2' else 'AL1' end);
end $function$;

commit;

-- ============================================================================
-- END OF FILE. Nothing above was executed.
-- ============================================================================
