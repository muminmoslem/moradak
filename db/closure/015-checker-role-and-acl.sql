-- ============================================================================
-- Moradak: Migration 015, checker role and its access (R3 part A, revision 2)
-- ----------------------------------------------------------------------------
-- REVIEW-ONLY ARTIFACT. NOT APPLIED to any database. Not executed anywhere.
--
-- WHAT THIS FILE DOES
--   1. Verifies the plan role mrdk_assurance_checker (B) if it already exists,
--      and creates it only if it does not. All seven role attributes are
--      checked, then every direct membership with its ADMIN, INHERIT and SET
--      options, then every indirect membership path. Any mismatch aborts.
--   2. Grants USAGE on schema sec to B.
--   3. Creates sec.v_session_assurance, a narrow view over public.sessions and
--      public.staff exposing only the columns the checker needs, owned by the
--      executor, with no grants to any application role.
--   4. Re-verifies that A still has no member before borrowing it, then grants
--      SELECT on the view and on the registry to B through the same
--      temporary-membership pattern, and proves the membership is gone.
--
-- WHY A VIEW INSTEAD OF GRANTING B ON public.sessions
--   B is meant to read one registry table. Granting B SELECT on public.sessions
--   would widen it to every staff session row, including token hashes of other
--   people. The view exposes the seven columns the decision needs and nothing
--   else, and it is not readable by anon, authenticated or service_role.
--
-- WHAT THIS FILE DOES NOT DO
--   No function yet (that is 016). No grant to an application role. No policy.
--   No change to public.sessions itself.
--
-- PRECONDITIONS
--   * Migrations 010, 012, 013 and 014 applied.
--   * The executor can create roles; 012 already proved or refused it.
--   * Preflight check 3b showed no member on either plan role.
--
-- STOP CONDITION
--   Any refused step raises and rolls the whole transaction back. Stage 3 stops.
--
-- ROLLBACK (non-destructive)
--   begin;
--     drop view sec.v_session_assurance;
--     revoke usage on schema sec from mrdk_assurance_checker;
--     drop role mrdk_assurance_checker;   -- only after 016 is rolled back
--   commit;
--   No row is touched and no application privilege changes.
-- ============================================================================

begin;

do $$
declare
  v_attr     record;
  v_members  integer;
  v_indirect integer;
  v_detail   text;
begin
  if exists (select 1 from pg_roles where rolname = 'mrdk_assurance_checker') then
    select rolcanlogin, rolsuper, rolcreatedb, rolcreaterole, rolreplication,
           rolbypassrls, rolinherit
      into v_attr
      from pg_roles where rolname = 'mrdk_assurance_checker';

    if v_attr.rolcanlogin or v_attr.rolsuper or v_attr.rolcreatedb
       or v_attr.rolcreaterole or v_attr.rolreplication or v_attr.rolbypassrls
       or not v_attr.rolinherit then
      raise exception 'pre-existing mrdk_assurance_checker has unexpected attributes (login=%, super=%, createdb=%, createrole=%, replication=%, bypassrls=%, inherit=%): stop',
        v_attr.rolcanlogin, v_attr.rolsuper, v_attr.rolcreatedb, v_attr.rolcreaterole,
        v_attr.rolreplication, v_attr.rolbypassrls, v_attr.rolinherit;
    end if;

    select count(*),
           string_agg(format('member=%s grantor=%s admin=%s inherit=%s set=%s',
                             pg_get_userbyid(m.member), pg_get_userbyid(m.grantor),
                             m.admin_option, m.inherit_option, m.set_option), '; ')
      into v_members, v_detail
      from pg_auth_members m
      join pg_roles r on r.oid = m.roleid
     where r.rolname = 'mrdk_assurance_checker';
    if v_members <> 0 then
      raise exception 'pre-existing mrdk_assurance_checker already has % direct membership(s) [%]: stop',
        v_members, v_detail;
    end if;

    select count(*), string_agg(x.rolname, ', ')
      into v_indirect, v_detail
      from pg_roles x
     where x.rolname <> 'mrdk_assurance_checker'
       and pg_has_role(x.oid, 'mrdk_assurance_checker', 'MEMBER');
    if v_indirect <> 0 then
      raise exception 'pre-existing mrdk_assurance_checker is reachable by % role(s) through membership [%]: stop',
        v_indirect, v_detail;
    end if;
  else
    execute 'create role mrdk_assurance_checker nologin nosuperuser nocreatedb nocreaterole noreplication nobypassrls';
  end if;

  execute 'grant usage on schema sec to mrdk_assurance_checker';
end $$;

create or replace view sec.v_session_assurance as
  select s.token_hash,
         s.staff_id,
         s.assurance_level,
         s.auth_method,
         s.authenticated_at,
         s.assured_at,
         s.expires_at,
         s.revoked_at,
         s.correlation_id,
         st.role,
         st.clinic_id
    from public.sessions s
    join public.staff st on st.id = s.staff_id;

revoke all on sec.v_session_assurance from public;
revoke all on sec.v_session_assurance from anon;
revoke all on sec.v_session_assurance from authenticated;
revoke all on sec.v_session_assurance from service_role;
grant select on sec.v_session_assurance to mrdk_assurance_checker;

do $$
declare
  v_exec     text := current_user;
  v_members  integer;
  v_indirect integer;
  v_detail   text;
begin
  select count(*),
         string_agg(format('member=%s grantor=%s admin=%s inherit=%s set=%s',
                           pg_get_userbyid(m.member), pg_get_userbyid(m.grantor),
                           m.admin_option, m.inherit_option, m.set_option), '; ')
    into v_members, v_detail
    from pg_auth_members m join pg_roles r on r.oid = m.roleid
   where r.rolname = 'mrdk_registry_owner';
  if v_members <> 0 then
    raise exception 'mrdk_registry_owner has % direct membership(s) [%] before the temporary grant: stop',
      v_members, v_detail;
  end if;

  select count(*), string_agg(x.rolname, ', ')
    into v_indirect, v_detail
    from pg_roles x
   where x.rolname <> 'mrdk_registry_owner'
     and pg_has_role(x.oid, 'mrdk_registry_owner', 'MEMBER');
  if v_indirect <> 0 then
    raise exception 'mrdk_registry_owner is reachable by % role(s) [%] before the temporary grant: stop',
      v_indirect, v_detail;
  end if;

  execute format('grant %I to %I', 'mrdk_registry_owner', v_exec);
  execute 'grant select on sec.assurance_requirements to mrdk_assurance_checker';
  execute format('revoke %I from %I', 'mrdk_registry_owner', v_exec);

  select count(*),
         string_agg(format('member=%s grantor=%s admin=%s inherit=%s set=%s',
                           pg_get_userbyid(m.member), pg_get_userbyid(m.grantor),
                           m.admin_option, m.inherit_option, m.set_option), '; ')
    into v_members, v_detail
    from pg_auth_members m join pg_roles r on r.oid = m.roleid
   where r.rolname = 'mrdk_registry_owner';
  if v_members <> 0 then
    raise exception 'registry owner still has % direct membership(s) [%]: stage stopped', v_members, v_detail;
  end if;

  select count(*), string_agg(x.rolname, ', ')
    into v_indirect, v_detail
    from pg_roles x
   where x.rolname <> 'mrdk_registry_owner'
     and pg_has_role(x.oid, 'mrdk_registry_owner', 'MEMBER');
  if v_indirect <> 0 then
    raise exception 'registry owner is still reachable by % role(s) [%]: stage stopped', v_indirect, v_detail;
  end if;
end $$;

commit;

-- ============================================================================
-- END OF FILE. Nothing above was executed.
-- ============================================================================
