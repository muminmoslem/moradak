-- ============================================================================
-- Moradak: Stage 0 preflight, read-only checks before any migration
-- Revision 2. Every statement below is a SELECT. No DDL, no DML, no role
-- switch, no settings change. Run on Staging in one session and keep the
-- output with the run timestamp: it is the evidence later stages are gated on.
--
-- GATES DEFINED HERE
--   G1  role creation capability. Cannot be proved read-only; see check 4.
--   G2  definition drift. If any hash in check 8 differs at apply time, the
--       file that rewrites that function is regenerated, not applied.
--   G3  signature drift. Check 8b proves every signature the package assumes
--       actually resolves; check 8c proves the new objects do not exist yet.
--   G4  state of the two plan roles, if they already exist. See check 3b.
-- ============================================================================

-- 1) Who is executing, and with which role attributes
select current_user as executor,
       session_user as session_user,
       (select rolsuper from pg_roles where rolname = current_user)       as is_super,
       (select rolcreaterole from pg_roles where rolname = current_user)  as flag_createrole,
       (select rolbypassrls from pg_roles where rolname = current_user)   as bypass_rls,
       (select pg_get_userbyid(datdba) from pg_database where datname = current_database()) as db_owner;

-- 2) Is supautils loaded, and does anything restrict privileged operations
select name, setting from pg_settings
 where name in ('shared_preload_libraries','session_preload_libraries',
                'pgrst.db_schemas','pgrst.db_schemas_extra','search_path')
 order by name;

-- 3) Roles this plan depends on, and whether they already exist
select rolname, rolcanlogin, rolsuper, rolcreaterole, rolbypassrls
  from pg_roles
 where rolname in ('mrdk_registry_owner','mrdk_assurance_checker','postgres',
                   'anon','authenticated','service_role','authenticator')
 order by rolname;

-- 3b) GATE G4: if either plan role already exists, its attributes and its
--     memberships decide whether 012 and 015 may run at all. 012 and 015 repeat
--     this verification inside their own transactions and abort on a mismatch.
select r.rolname,
       r.rolcanlogin, r.rolsuper, r.rolcreatedb, r.rolcreaterole, r.rolreplication, r.rolbypassrls,
       (select count(*) from pg_auth_members m where m.roleid = r.oid) as direct_members,
       (select count(*) from pg_roles x
         where x.rolname <> r.rolname
           and pg_has_role(x.oid, r.oid, 'MEMBER')) as indirect_members
  from pg_roles r
 where r.rolname in ('mrdk_registry_owner','mrdk_assurance_checker');

-- 4) GATE G1: role creation capability.
--    rolcreaterole = true is a pre-condition, NOT proof. supautils is loaded on
--    this project and can reserve names or refuse privileged operations while
--    the flag stays true. Nothing readable from the catalog proves the ability.
--    The only proof is migration 012 itself: it creates the role, verifies its
--    attributes, transfers ownership and raises if any step is refused. A
--    failure there is the stop signal, and the transaction rolls back whole.
--    If flag_createrole is false, do not attempt 012 or 015 at all.
select (select rolcreaterole from pg_roles where rolname = current_user) as flag_createrole,
       (select count(*) from pg_settings
         where name in ('shared_preload_libraries','session_preload_libraries')
           and setting ilike '%supautils%') as supautils_loaded,
       case
         when (select rolcreaterole from pg_roles where rolname = current_user) is not true
           then 'STOP: executor cannot create roles, 012 and 015 cannot run'
         when (select count(*) from pg_settings
                where name in ('shared_preload_libraries','session_preload_libraries')
                  and setting ilike '%supautils%') > 0
           then 'PROCEED TO 012 AS THE TEST: supautils loaded, ability unproven until 012 runs'
         else 'PROCEED TO 012 AS THE TEST: flag present, ability unproven until 012 runs'
       end as gate_g1;

-- 5) GATE G4 input: state of schema sec. PUBLIC is a pseudo-role with grantee 0
--    and has no row in pg_roles, so it is read through aclexplode, never
--    through has_schema_privilege, which takes a real role name.
select n.nspname,
       pg_get_userbyid(n.nspowner) as owner,
       coalesce(n.nspacl::text,'(default)') as acl,
       has_schema_privilege('anon','sec','USAGE')          as anon_usage,
       has_schema_privilege('authenticated','sec','USAGE') as authn_usage,
       has_schema_privilege('service_role','sec','USAGE')  as svc_usage,
       exists (select 1 from aclexplode(coalesce(n.nspacl, acldefault('n', n.nspowner))) a
                where a.grantee = 0 and a.privilege_type = 'USAGE') as public_usage
  from pg_namespace n where n.nspname in ('sec','public') order by n.nspname;

-- 5b) PUBLIC on the audit table, same reason
select exists (select 1 from aclexplode(coalesce(c.relacl, acldefault('r', c.relowner))) a
                where a.grantee = 0 and a.privilege_type = 'SELECT') as public_select_on_audit,
       coalesce(c.relacl::text,'(default)') as acl
  from pg_class c where c.oid = 'sec.audit_log'::regclass;

-- 5c) Full ACL expansion for schema sec and its tables, with grantee names.
--     The readable form of the same fact: who holds what, PUBLIC included.
--     PUBLIC is grantee 0 and has no row in pg_roles, so pg_get_userbyid
--     returns an OID placeholder for it; the case below names it correctly.
select 'schema' as object, n.nspname as name,
       case when a.grantee = 0 then 'PUBLIC' else pg_get_userbyid(a.grantee) end as grantee,
       a.privilege_type, a.is_grantable
  from pg_namespace n,
       aclexplode(coalesce(n.nspacl, acldefault('n', n.nspowner))) a
 where n.nspname = 'sec'
union all
select 'table', c.relname,
       case when a.grantee = 0 then 'PUBLIC' else pg_get_userbyid(a.grantee) end,
       a.privilege_type, a.is_grantable
  from pg_class c
  join pg_namespace n on n.oid = c.relnamespace,
       aclexplode(coalesce(c.relacl, acldefault('r', c.relowner))) a
 where n.nspname = 'sec' and c.relkind = 'r'
 order by 1,2,3;

-- 6) Tables and default privileges in sec
select c.relname,
       pg_get_userbyid(c.relowner) as owner,
       c.relrowsecurity as rls_on,
       coalesce(c.relacl::text,'(default)') as acl,
       (select count(*) from pg_policy p where p.polrelid = c.oid) as policies
  from pg_class c join pg_namespace n on n.oid = c.relnamespace
 where n.nspname = 'sec' and c.relkind = 'r'
 order by c.relname;

select coalesce(d.defaclnamespace::regnamespace::text,'(global)') as scope,
       pg_get_userbyid(d.defaclrole) as grantor,
       d.defaclobjtype as objtype,
       d.defaclacl::text as acl
  from pg_default_acl d
 where d.defaclnamespace in (0, 'sec'::regnamespace, 'public'::regnamespace)
 order by 1,3;

-- 7) Snapshot of routine ACLs (evidence for the R5 rollback)
select n.nspname as schema, p.proname, pg_get_function_identity_arguments(p.oid) as args,
       pg_get_userbyid(p.proowner) as owner,
       coalesce(p.proacl::text,'(default = EXECUTE to PUBLIC)') as acl
  from pg_proc p join pg_namespace n on n.oid = p.pronamespace
 where n.nspname in ('public','sec')
 order by 1,2;

-- 8) GATE G2: the exact function sets this package touches, matched to the file
--    that touches them. Three groups, three different actions:
--      REPLACE      the file rewrites the definition: its live body is captured
--                   and its hash must match before the rewrite
--      REVOKE ONLY  the file removes EXECUTE from the existing definition and
--                   does not touch the body
--      CREATE       the object must be absent; nothing is replaced
--    Expected totals: REPLACE 6, REVOKE ONLY 2, CREATE 6. The per_file_action
--    count column makes a file that grows or loses a function visible here.
with touched(file_id, action, sig) as (values
  ('013','REPLACE','public._me(text)'),
  ('013','REPLACE','public.admin_set_pw(text,text,text)'),
  ('013','REPLACE','public.admin_2fa_reset(text,text)'),
  ('014','REPLACE','public.admin_login(text,text,text)'),
  ('014','REPLACE','public.admin_login_auth()'),
  ('016','REPLACE','public.admin_add_staff(text,text,text,text,text,uuid)'),
  ('019','REVOKE ONLY','public.admin_first_pw(text,text)'),
  ('020','REVOKE ONLY','public.export_all(text)'),
  ('013','CREATE','sec.revoke_sessions(uuid,text,text)'),
  ('015','CREATE','sec.v_session_assurance'),
  ('016','CREATE','sec.require_assurance(text,text)'),
  ('017','CREATE','sec.log_assurance(text,text,text,text,uuid,jsonb)'),
  ('018','CREATE','public.has_perm_aal2(uuid,text)'),
  ('019','CREATE','public.admin_first_pw(text,text,text)'),
  ('020','CREATE','public.export_all(text,text)')
)
select t.file_id, t.action, t.sig,
       count(*) over (partition by t.file_id, t.action) as per_file_action_count,
       case when t.action = 'CREATE' then to_regprocedure(t.sig) is null
            else to_regprocedure(t.sig) is not null end as precondition_ok,
       case when t.action = 'CREATE' or to_regprocedure(t.sig) is null then null
            else md5(pg_get_functiondef(to_regprocedure(t.sig))) end as def_md5
  from touched t
 order by t.file_id, t.action, t.sig;

-- 8a) The three totals the package states, next to what the catalog holds now.
--    A mismatch here means the deployed surface is not the one the package was
--    written against, and every later hash comparison would be meaningless.
select 6 as replace_expected, 2 as revoke_only_expected, 6 as create_expected,
       (select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
         where n.nspname = 'public'
           and p.proname in ('_me','admin_set_pw','admin_2fa_reset','admin_login',
                             'admin_login_auth','admin_add_staff')) as replace_found,
       (select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
         where n.nspname = 'public'
           and p.proname in ('admin_first_pw','export_all')) as revoke_only_found;

-- 8b) GATE G3: the signatures the package assumes must resolve exactly.
--     A NULL here means the migration file was written against a different
--     signature than the one deployed.
select v.sig,
       to_regprocedure(v.sig) is not null as resolves,
       coalesce((select pg_get_userbyid(p.proowner) from pg_proc p
                  where p.oid = to_regprocedure(v.sig)),'(absent)') as owner
  from (values
    ('public._me(text)'),
    ('public.admin_login(text,text,text)'),
    ('public.admin_login_auth()'),
    ('public.admin_link_auth(text)'),
    ('public.admin_set_pw(text,text,text)'),
    ('public.admin_2fa_reset(text,text)'),
    ('public.admin_add_staff(text,text,text,text,text,uuid)'),
    ('public.admin_first_pw(text,text)'),
    ('public.export_all(text)'),
    ('public.has_perm(uuid,text)'),
    ('sec.log_me(staff,text,text,text,jsonb,jsonb)'),
    ('sec.totp(text,bigint)'),
    ('sec.totp_match(text,text,bigint)'),
    ('sec.b32gen()'),
    ('sec.b32dec(text)'),
    ('auth.uid()'),
    ('auth.jwt()')
  ) v(sig) order by 1;

-- 8c) GATE G3: objects the package CREATES must be absent before it runs.
--     A present object means a previous attempt or a different change already
--     used the name, and the file would silently replace it.
select v.sig,
       to_regprocedure(v.sig) is null as absent
  from (values
    ('sec.revoke_sessions(uuid,text,text)'),
    ('sec.require_assurance(text,text)'),
    ('sec.log_assurance(text,text,text,text,uuid,jsonb)'),
    ('public.has_perm_aal2(uuid,text)'),
    ('public.admin_first_pw(text,text,text)'),
    ('public.export_all(text,text)')
  ) v(sig) order by 1;

-- 8d) Columns the package adds must be absent, and the ones it depends on must
--     be present with the expected type.
select 'sessions.epoch' as col, to_regclass('public.sessions') is not null as tbl,
       (select count(*) from information_schema.columns
         where table_schema='public' and table_name='sessions'
           and column_name in ('epoch','revoked_at','revocation_reason','assurance_level',
                               'auth_method','authenticated_at','assured_at','correlation_id')) as new_cols_present,
       (select count(*) from information_schema.columns
         where table_schema='public' and table_name='sessions'
           and column_name in ('token_hash','staff_id','expires_at')) as base_cols_present,
       (select count(*) from information_schema.columns
         where table_schema='public' and table_name='staff'
           and column_name in ('sessions_epoch','disabled_at')) as staff_new_cols_present;

-- 9) The live-only functions: record that they exist and capture their hash.
--    None of them is wired by this package. admin_set_staff_status in
--    particular must not be assumed safe before its live definition is read.
select p.oid::regprocedure::text as signature,
       pg_get_userbyid(p.proowner) as owner,
       md5(pg_get_functiondef(p.oid)) as def_md5
  from pg_proc p join pg_namespace n on n.oid = p.pronamespace
 where n.nspname = 'public'
   and p.proname in ('admin_set_staff_status','admin_reset_staff_pw','admin_first_pw_auth','admin_me')
 order by 1;

-- 10) Sessions and staff shape before the new columns exist
select count(*) as sessions_total,
       count(*) filter (where expires_at > now()) as sessions_live,
       count(distinct staff_id) as staff_with_sessions
  from public.sessions;

select count(*) as staff_total,
       count(*) filter (where totp_on) as staff_with_totp,
       count(*) filter (where pw_hash is null) as staff_without_password
  from public.staff;

-- ============================================================================
-- END OF FILE. Read-only. Nothing above changes any state.
-- ============================================================================
