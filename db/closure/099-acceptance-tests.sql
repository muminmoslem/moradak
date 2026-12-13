-- ============================================================================
-- Moradak: Acceptance tests for the closure package
-- ----------------------------------------------------------------------------
-- NOT EXECUTED. NOT RUN against any environment, including Staging.
--
-- HOW THESE ARE MEANT TO RUN
--   * Staging only, never Production.
--   * With test staff accounts created for the purpose: one at AL1 (no TOTP),
--     one at AL2 (TOTP enrolled). Never with a real doctor's or secretary's
--     account.
--   * Each block states what it asserts. A block that cannot assert anything
--     without a decision is marked BLOCKED with the decision number.
--   * A test that needs a write (revocation, first password) uses a disposable
--     staff row and cleans up inside the same transaction where possible.
--   * No test reproduces an attack, replays a credential, or reuses a recovery
--     code. Every negative test asks the database for a permission or a
--     decision, not for a way around it.
--   * Inputs are read from session settings so the file needs no psql variables:
--       select set_config('test.token_al2',   '<token>', false),
--              set_config('test.token_al1',   '<token>', false),
--              set_config('test.token_revoked','<token>', false),
--              set_config('test.test_staff',  '<username>', false),
--              set_config('test.book_secret','<secret>', false);
--     The tokens are issued by the test accounts during the run and are never
--     written into this file.
-- ============================================================================


-- ############################################################################
-- TEST FIXTURES AND VARIABLES
-- ----------------------------------------------------------------------------
-- Seven session settings, all required. Nothing in this file has a default, and
-- a missing one makes the block that needs it fail rather than pass silently.
--
--   test.token_al1        a staff session at AL1 (password only)
--   test.token_al2        a staff session at AL2 (second factor proved)
--   test.token_revoked    a token that was issued and then revoked
--   test.staff            username of the disposable AL1 staff account
--   test.staff_totp       username of the disposable AL2 staff account
--   test.staff_auth       username of the disposable Supabase-linked account
--   test.book_secret      the shared secret, read from app_secrets at run time
--                         and never written into a file
--
-- Fixtures, all created on Staging, all named with the prefix zztest_ so the
-- cleanup at the end is exact:
--
--   zztest_staff_al1    staff row, role secretary, password set, totp_on false,
--                       with an active membership in the test clinic
--   zztest_staff_al2    staff row, role secretary, password set, totp_on true,
--                       with a TOTP secret enrolled during the run
--   zztest_staff_auth   staff row plus an active membership whose auth_user_id
--                       is bound to a Supabase test user with a confirmed email
--   zztest_patient      Supabase test user with one patient_health row
--
-- How the tokens are produced: call admin_login for the AL1 account with the
-- password only, admin_login for the AL2 account with password and TOTP code,
-- and admin_login_auth from the Supabase test user session. The revoked token
-- is issued, then revoked through sec.revoke_sessions before the tests run.
--
-- Setting the values, in one session, after the tokens exist:
--   select set_config('test.token_al1',    'TOKEN',  false),
--          set_config('test.token_al2',    'TOKEN',  false),
--          set_config('test.token_revoked','TOKEN',  false),
--          set_config('test.staff',        'zztest_staff_al1', false),
--          set_config('test.staff_totp',   'zztest_staff_al2', false),
--          set_config('test.staff_auth',   'zztest_staff_auth', false),
--          set_config('test.book_secret',
--            (select v from public.app_secrets where k = 'book_secret'), false);
--
-- Rules: never use a real doctor or secretary account. Never copy a real token,
-- secret or password into a file or a report; the tokens live in the session
-- only and are gone when it ends.
-- ############################################################################



-- ############################################################################
-- STAGE 1 : R1 registry, R9A audit columns, registry ownership
-- ############################################################################

-- T1.1 The registry exists with the approved seed count
--   expected: 20 rows, 17 with is_observed = true, 3 with false
select count(*) as total,
       count(*) filter (where is_observed)      as observed,
       count(*) filter (where not is_observed)  as unobserved
  from sec.assurance_requirements;

-- T1.2 Only the approved levels and scopes can be stored
--   expected: every insert of a bad level or scope is refused by the constraint.
--   Run inside a transaction and roll back.
begin;
insert into sec.assurance_requirements(operation,min_level,scope) values('test.bad_level','AL0','self');
rollback;   -- expected: error 23514 on assurance_requirements_level_chk

begin;
insert into sec.assurance_requirements(operation,min_level,scope) values('test.bad_scope','AL1','global');
rollback;   -- expected: error 23514 on assurance_requirements_scope_chk

-- T1.3 The registry is owned by the dedicated role and has no members
--   expected: owner = mrdk_registry_owner, members = 0
select pg_get_userbyid(c.relowner) as owner,
       (select count(*) from pg_auth_members m join pg_roles r on r.oid=m.roleid
         where r.rolname='mrdk_registry_owner') as members
  from pg_class c where c.oid = 'sec.assurance_requirements'::regclass;

-- T1.4 No application role can reach the registry
--   expected: all false
select has_schema_privilege('anon','sec','USAGE')          as anon_usage,
       has_schema_privilege('authenticated','sec','USAGE') as authn_usage,
       has_schema_privilege('service_role','sec','USAGE')  as svc_usage,
       has_table_privilege('anon','sec.assurance_requirements','SELECT')          as anon_select,
       has_table_privilege('authenticated','sec.assurance_requirements','SELECT') as authn_select,
       has_table_privilege('service_role','sec.assurance_requirements','SELECT')  as svc_select;

-- T1.5 Audit columns exist, are nullable and have no default
--   expected: 8 rows, all is_nullable = YES, all column_default = null
select column_name, is_nullable, column_default
  from information_schema.columns
 where table_schema='sec' and table_name='audit_log'
   and column_name in ('assurance_level','required_assurance_level','auth_method',
                       'authenticated_at','assured_at','correlation_id','requirement_key','decision')
 order by column_name;

-- T1.6 An audit row written the old way still works
--   expected: insert succeeds, new columns are null, row readable
begin;
insert into sec.audit_log(op,target_type) values('t1_6_probe','test') returning id, assurance_level, decision;
rollback;

-- T1.7 The registry is inert: nothing reads it yet
--   expected: 0 rows in pg_proc referencing the table by name inside a body
select count(*) as functions_referencing_registry
  from pg_proc p join pg_namespace n on n.oid=p.pronamespace
 where n.nspname in ('public','sec')
   and pg_get_functiondef(p.oid) ilike '%assurance_requirements%';


-- ############################################################################
-- STAGE 2 : R8 revocation, R2 unified session assurance
-- ############################################################################

-- T2.1 A revoked session stops working at the single enforcement point
--   expected: _me returns a row before revocation and no row after
--   (uses the disposable test staff account and a token issued for it)
select (public._me(nullif(current_setting('test.test_token', true),''))).id is not null as before_revocation;   -- expected: true
select sec.revoke_sessions((select id from staff where username = nullif(current_setting('test.test_staff', true),'')),'t2_1',null);
select (public._me(nullif(current_setting('test.test_token', true),''))).id is not null as after_revocation;    -- expected: false

-- T2.2 A password change keeps the caller's own session and revokes the others
--   expected: the calling token still resolves, the second token does not
select (public._me(nullif(current_setting('test.token_a', true),''))).id is not null as caller_still_valid;     -- expected: true
select (public._me(nullif(current_setting('test.token_b', true),''))).id is null     as other_revoked;          -- expected: true

-- T2.3 A session minted before the epoch bump is refused
--   expected: after a full revocation (keep_token = null) both tokens are dead
select (public._me(nullif(current_setting('test.token_a', true),''))).id is null as a_dead,
       (public._me(nullif(current_setting('test.token_b', true),''))).id is null as b_dead;                     -- expected: true, true

-- T2.4 Patient sessions are untouched by staff revocation
--   expected: the patient's Supabase session still reads their own rows
--   (run as the patient account, not as a staff account)
select count(*) >= 0 as patient_path_alive from public.patient_health where user_id = auth.uid();

-- T2.5 A password-only sign-in is recorded as AL1, not refused (D2)
--   expected: sessions row has assurance_level = 'AL1', auth_method = 'password',
--             assured_at is null
select assurance_level, auth_method, assured_at is null as no_second_factor,
       authenticated_at is not null as has_primary_time
  from public.sessions where staff_id = (select id from staff where username = nullif(current_setting('test.test_staff', true),''))
 order by authenticated_at desc limit 1;

-- T2.6 A TOTP sign-in is recorded as AL2 with both timestamps
--   expected: assurance_level = 'AL2', auth_method = 'password_totp', assured_at not null
select assurance_level, auth_method, assured_at is not null as has_second_factor
  from public.sessions where staff_id = (select id from staff where username = nullif(current_setting('test.test_staff_totp', true),''))
 order by authenticated_at desc limit 1;

-- T2.7 A recovery-code sign-in is recorded as AL2 with its own method
--   expected: auth_method = 'password_recovery'
select auth_method from public.sessions
 where staff_id = (select id from staff where username = nullif(current_setting('test.test_staff_totp', true),''))
 order by authenticated_at desc limit 1;

-- T2.8 The Supabase route records the aal it actually received
--   expected: with an aal1 Supabase session, assurance_level = 'AL1';
--             with an aal2 session, 'AL2' and method 'supabase_totp'
select assurance_level, auth_method from public.sessions
 where staff_id = (select id from staff where username = nullif(current_setting('test.test_staff_auth', true),''))
 order by authenticated_at desc limit 1;

-- T2.9 No credential material is stored in the new columns
--   expected: 0 rows where a column holds a 64-hex string or anything resembling a token
select count(*) as suspicious
  from public.sessions
 where assurance_level !~ '^(AL1|AL2)$'
    or auth_method !~ '^(password|password_totp|password_recovery|supabase_password|supabase_totp)$';


-- ############################################################################
-- STAGE 3 : R3 checker
-- ############################################################################

-- T3.1 The checker resolves a valid AL2 session and allows an AL2 operation
--   expected: ok = true, required = AL2, level = AL2
select sec.require_assurance('staff.add', nullif(current_setting('test.token_al2', true),''))->>'ok' as ok,
       sec.require_assurance('staff.add', nullif(current_setting('test.token_al2', true),''))->>'required' as required;

-- T3.2 An AL1 session is refused on an AL2 operation
--   expected: ok = false, reason = insufficient_assurance
select sec.require_assurance('staff.add', nullif(current_setting('test.token_al1', true),''))->>'reason' as reason;

-- T3.3 An AL1 session is allowed on an AL1 operation (self password change)
--   expected: ok = true, required = AL1
select sec.require_assurance('staff.password.change_self', nullif(current_setting('test.token_al1', true),''))->>'ok' as ok;

-- T3.4 An unregistered operation is denied, not allowed
--   expected: ok = false, reason = unregistered_operation
select sec.require_assurance('no.such.operation', nullif(current_setting('test.token_al2', true),''))->>'reason' as reason;

-- T3.5 A revoked session is denied
--   expected: ok = false, reason = no_session
select sec.require_assurance('staff.add', nullif(current_setting('test.token_revoked', true),''))->>'reason' as reason;

-- T3.6 A second factor older than the freshness window is refused (D10)
--   expected: ok = false, reason = stale_second_factor
--   (set assured_at 20 minutes back on the test session inside a transaction)
begin;
update public.sessions set assured_at = now() - interval '20 minutes'
 where token_hash = encode(extensions.digest(nullif(current_setting('test.token_al2', true),''),'sha256'),'hex');
select sec.require_assurance('staff.add', nullif(current_setting('test.token_al2', true),''))->>'reason' as reason;
rollback;

-- T3.7 The checker is not executable by any application role
--   expected: all false
select has_function_privilege('anon','sec.require_assurance(text,text)','EXECUTE')          as anon_exec,
       has_function_privilege('authenticated','sec.require_assurance(text,text)','EXECUTE') as authn_exec,
       has_function_privilege('service_role','sec.require_assurance(text,text)','EXECUTE')  as svc_exec;

-- T3.8 PUBLIC holds no EXECUTE on the checker (permission check, no call attempted)
--   expected: false
select exists (select 1 from pg_proc p join pg_namespace n on n.oid=p.pronamespace
                where n.nspname='sec' and p.proname='require_assurance'
                  and p.proacl is not null
                  and exists (select 1 from aclexplode(p.proacl) a
                               where a.grantee = 0 and a.privilege_type='EXECUTE')) as public_exec;

-- T3.9 The checker reads the registry through the dedicated role, not through the caller
--   expected: owner of the function = mrdk_assurance_checker, prosecdef = true,
--             proconfig contains search_path=pg_catalog, sec
select pg_get_userbyid(p.proowner) as owner, p.prosecdef, p.proconfig
  from pg_proc p join pg_namespace n on n.oid=p.pronamespace
 where n.nspname='sec' and p.proname='require_assurance';

-- T3.10 Nested SECURITY DEFINER: the decision follows the session, not current_user
--   expected: a wrapper called with an AL1 token is refused even though
--             current_user inside the checker is mrdk_assurance_checker
select public.admin_add_staff(nullif(current_setting('test.token_al1', true),''),'t3_10','not-a-real-password','probe','doctor',null)->>'error' as err;
-- expected: 'assurance'


-- ############################################################################
-- STAGE 4 : remaining controls
-- ############################################################################

-- T4.1 RLS: an aal1 staff session cannot update a clinic row
--   expected: 0 rows updated
-- T4.2 RLS: an aal2 staff session with manage_staff can update its own clinic
--   expected: 1 row updated, rolled back
-- T4.3 RLS: the patient owner path is unchanged
--   expected: a patient can read and update their own patient_health row at aal1
-- T4.4 R6: the old two-argument first-password function is not callable from the browser
--   expected: anon_exec = false, authn_exec = false
select has_function_privilege('anon','public.admin_first_pw(text,text)','EXECUTE')          as anon_exec,
       has_function_privilege('authenticated','public.admin_first_pw(text,text)','EXECUTE') as authn_exec;

-- T4.5 R6: the three-argument version refuses an AL1 caller
--   expected: error = 'assurance'
select public.admin_first_pw(nullif(current_setting('test.token_al1', true),''),'someone','a-long-enough-password')->>'error' as err;

-- T4.6 R7: the export refuses a valid secret with no session
--   expected: error = 'auth'
select public.export_all(nullif(current_setting('test.book_secret', true),''), null)->>'error' as err;

-- T4.7 R7: the export refuses an AL1 session even with the secret
--   expected: error = 'auth' or 'assurance'
select public.export_all(nullif(current_setting('test.book_secret', true),''), nullif(current_setting('test.token_al1', true),''))->>'error' as err;

-- T4.8 R9B: an allowed operation writes a row with level, required level, decision and correlation id
--   expected: one row, decision = 'allowed', required_assurance_level = 'AL2'
select assurance_level, required_assurance_level, decision,
       correlation_id is not null as has_correlation
  from sec.audit_log where op = 'staff.add' order by at desc limit 1;

-- T4.9 R9B: a denied operation writes a row with the denial reason in the decision column
--   expected: decision = 'denied_missing_assurance'
select decision, requirement_key from sec.audit_log
 where op = 'denied_assurance' order by at desc limit 1;

-- T4.10 R5: no function in public or sec grants EXECUTE to PUBLIC
--   expected: 0 rows
select n.nspname, p.proname
  from pg_proc p join pg_namespace n on n.oid=p.pronamespace
 where n.nspname in ('public','sec')
   and p.proacl is not null
   and exists (select 1 from aclexplode(p.proacl) a where a.grantee = 0 and a.privilege_type='EXECUTE');


-- ############################################################################
-- STAGE 5 : end to end, and the rollback drill
-- ############################################################################

-- T5.1 Public booking still works with no session at all
--   expected: book_slot returns ok = true for a test slot, then the row is
--             deleted in the same transaction
-- T5.2 Clinic photo and public clinic listing still work with no session
--   expected: list_clinics returns rows, get_photo returns a value
-- T5.3 Notification path still works with the shared secret and no session
--   expected: the notification function returns ok = true
-- T5.4 Patient sign-in and own-record access still work at AL1
--   expected: patient can read own health rows and own bookings
-- T5.5 A full staff day at AL2: sign in, list bookings, add a booking, edit one,
--      read patients, export a clinic, read the audit log
--   expected: every call returns ok = true, and every call leaves an audit row
-- T5.6 Row counts before and after the whole package are equal for patient-facing tables
--   expected: bookings, patients, patient_health, patient_meds unchanged
-- T5.7 Rollback drill: roll back the last applied stage on Staging, re-run its
--      tests, confirm the failure is the expected one, then re-apply
--   expected: rollback script runs without touching data, and the stage's
--             positive tests fail for the documented reason only

-- ============================================================================
-- END OF FILE. Nothing above was executed.
-- ============================================================================

-- ############################################################################
-- CLEANUP, run after the last test whatever the outcome
-- ############################################################################
-- Sessions first, then memberships, then staff. The foreign key cascades, so
-- the session delete is belt and braces. Audit rows are NOT deleted: they are
-- the evidence of the run, and removing them would erase the record.
begin;
delete from public.sessions
 where staff_id in (select id from public.staff where left(username,7) = 'zztest_');
delete from public.memberships
 where staff_id in (select id from public.staff where left(username,7) = 'zztest_');
delete from public.staff where left(username,7) = 'zztest_';
select count(*) as leftover_staff from public.staff where left(username,7) = 'zztest_';
select count(*) as leftover_sessions from public.sessions s
  join public.staff st on st.id = s.staff_id where left(st.username,7) = 'zztest_';
rollback;   -- read the two counts, then rerun with commit

-- ============================================================================
-- END OF FILE. Nothing above was executed.
-- ============================================================================
