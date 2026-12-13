-- ============================================================================
-- Moradak: Migration 012, registry ownership separation (revision 2)
-- Design items: R1 + ACL deltas T-1, T-3, T-5, T-6 from the approved R3
-- identity design (D1-D11 approved, R3 approved in principle).
-- ----------------------------------------------------------------------------
-- REVIEW-ONLY ARTIFACT. NOT APPLIED to any database. Not executed anywhere.
--
-- WHAT THIS FILE DOES
--   1. Verifies the plan role mrdk_registry_owner (A) if it already exists, and
--      creates it only if it does not. All seven role attributes are checked,
--      then every direct membership with its ADMIN, INHERIT and SET options,
--      then every indirect membership path. Any mismatch aborts the file.
--   2. Grants USAGE on schema sec to A.
--   3. Grants A to the executing role for the duration of this transaction only.
--   4. Transfers ownership of sec.assurance_requirements from the executor to A.
--   5. Revokes the temporary membership and proves, by reading, that neither a
--      direct nor an indirect member remains.
--
-- WHAT THIS FILE DOES NOT DO
--   No grant to anon, authenticated or service_role. No policy. No function.
--   No default-privilege change. No data change. No seed change.
--
-- WHY A PRE-EXISTING ROLE IS VERIFIED, NOT TRUSTED
--   "if not exists create" would silently adopt a role someone else created
--   with LOGIN, or with a superuser flag, or with members that make the
--   separation meaningless. The role is a security boundary here, so its
--   attributes and its membership graph are part of the precondition.
--
-- PRECONDITIONS (measured on Staging, not assumed here)
--   * The executor must be able to CREATE ROLE. Measured: postgres has
--     rolcreaterole = true, but supautils is loaded on this project and may
--     refuse privileged operations. This file is the real test of that
--     ability, and it ABORTS if any step is refused.
--   * The executor must own schema sec, or be a member of its owner.
--   * The executor must already own sec.assurance_requirements (migration 010).
--   * Preflight check 3b showed no member on either plan role.
--
-- WHY THE MEMBERSHIP IS INSIDE THE TRANSACTION
--   ALTER ... OWNER TO requires the executor to be a member of the new owner.
--   Granting and revoking inside one transaction means the authority never
--   exists outside it, and the verification block proves it is gone.
--
-- STOP CONDITION
--   If this block raises, the transaction rolls back and stage 1 stops. Do not
--   retry with a different executor, and do not pre-create the role by hand,
--   without a separate decision.
--
-- ROLLBACK (non-destructive)
--   begin;
--     alter table sec.assurance_requirements owner to postgres;
--     revoke usage on schema sec from mrdk_registry_owner;
--     drop role mrdk_registry_owner;      -- only after ownership is back
--   commit;
--   The table, its rows and its privileges survive; nothing is renamed or
--   dropped, and no privilege is revoked from any application role.
-- ============================================================================

begin;

do $$
declare
  v_exec     text := current_user;
  v_attr     record;
  v_members  integer;
  v_indirect integer;
  v_detail   text;
  v_owner    text;
begin
  if exists (select 1 from pg_roles where rolname = 'mrdk_registry_owner') then
    select rolcanlogin, rolsuper, rolcreatedb, rolcreaterole, rolreplication,
           rolbypassrls, rolinherit
      into v_attr
      from pg_roles where rolname = 'mrdk_registry_owner';

    if v_attr.rolcanlogin or v_attr.rolsuper or v_attr.rolcreatedb
       or v_attr.rolcreaterole or v_attr.rolreplication or v_attr.rolbypassrls
       or not v_attr.rolinherit then
      raise exception 'pre-existing mrdk_registry_owner has unexpected attributes (login=%, super=%, createdb=%, createrole=%, replication=%, bypassrls=%, inherit=%): stop',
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
     where r.rolname = 'mrdk_registry_owner';
    if v_members <> 0 then
      raise exception 'pre-existing mrdk_registry_owner already has % direct membership(s) [%]: stop',
        v_members, v_detail;
    end if;

    select count(*), string_agg(x.rolname, ', ')
      into v_indirect, v_detail
      from pg_roles x
     where x.rolname <> 'mrdk_registry_owner'
       and pg_has_role(x.oid, 'mrdk_registry_owner', 'MEMBER');
    if v_indirect <> 0 then
      raise exception 'pre-existing mrdk_registry_owner is reachable by % role(s) through membership [%]: stop',
        v_indirect, v_detail;
    end if;
  else
    execute 'create role mrdk_registry_owner nologin nosuperuser nocreatedb nocreaterole noreplication nobypassrls';
  end if;

  execute 'grant usage on schema sec to mrdk_registry_owner';

  execute format('grant %I to %I', 'mrdk_registry_owner', v_exec);

  execute 'alter table sec.assurance_requirements owner to mrdk_registry_owner';

  execute format('revoke %I from %I', 'mrdk_registry_owner', v_exec);

  select count(*),
         string_agg(format('member=%s grantor=%s admin=%s inherit=%s set=%s',
                           pg_get_userbyid(m.member), pg_get_userbyid(m.grantor),
                           m.admin_option, m.inherit_option, m.set_option), '; ')
    into v_members, v_detail
    from pg_auth_members m
    join pg_roles r on r.oid = m.roleid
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

  select pg_get_userbyid(c.relowner) into v_owner
    from pg_class c where c.oid = 'sec.assurance_requirements'::regclass;
  if v_owner <> 'mrdk_registry_owner' then
    raise exception 'ownership transfer did not take effect (owner=%)', v_owner;
  end if;
end $$;

commit;

-- ============================================================================
-- END OF FILE. Nothing above was executed.
-- ============================================================================
