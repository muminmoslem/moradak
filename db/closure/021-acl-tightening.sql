-- ============================================================================
-- Moradak: Migration 021 : Routine privilege tightening (design item R5)
-- ----------------------------------------------------------------------------
-- REVIEW-ONLY ARTIFACT. NOT APPLIED to any database. Not executed anywhere.
--
-- WHY THIS IS LAST
--   It is the only step whose blast radius is every route at once. D8 puts it
--   after every functional item so that a broken route is a privilege question,
--   not an ambiguous mix of privilege and logic.
--
-- WHAT THIS FILE DOES
--   1. Revokes EXECUTE from PUBLIC on every function in schema public and in
--      schema sec. PUBLIC is the implicit default; no application route needs
--      it, and removing it takes away the accidental grant that a new function
--      inherits.
--   2. Re-grants EXECUTE on public functions to anon, authenticated and
--      service_role, so effective access for the application is unchanged.
--   3. Grants EXECUTE on the sec helper functions the public wrappers call to
--      the roles that own those wrappers, derived from pg_proc and from each
--      wrapper's own definition, because those calls were relying on the PUBLIC
--      grant that step 1 removes. The executing role is never assumed to be the
--      wrapper owner.
--
-- WHAT THIS FILE DOES NOT DO
--   It does not narrow which anon-callable functions exist. That list needs the
--   application's route map, which is not in the saved export. The commented
--   block at the end shows the shape of that step; it is deliberately not
--   executable here.
--
-- PRECONDITIONS
--   * All earlier stages applied and their acceptance tests passed.
--   * A snapshot of the current routine ACLs exists (preflight check 7).
--
-- ROLLBACK (non-destructive)
--   grant execute on all functions in schema public to public;
--   grant execute on all functions in schema sec to public;
--   That restores today's state exactly; no function body changes.
-- ============================================================================

begin;

revoke execute on all functions in schema public from public;
revoke execute on all functions in schema sec from public;

grant execute on all functions in schema public to anon, authenticated, service_role;

do $$
declare
  h record;
  r record;
  n integer := 0;
  c integer;
begin
  -- For each helper whose PUBLIC grant step 1 removed, find the roles that
  -- actually own the public functions whose body calls it, and grant to those
  -- roles. The executor is not assumed to be the caller's owner: a grant to the
  -- wrong role leaves the wrapper unable to call the helper while every check
  -- still looks satisfied.
  for h in
    select * from (values
      ('sec.log_me(staff, text, text, text, jsonb, jsonb)',          'log_me'),
      ('sec.totp(text, bigint)',                                    'totp'),
      ('sec.totp_match(text, text, bigint)',                        'totp_match'),
      ('sec.b32gen()',                                              'b32gen'),
      ('sec.b32dec(text)',                                          'b32dec'),
      ('sec.revoke_sessions(uuid, text, text)',                     'revoke_sessions'),
      ('sec.require_assurance(text, text)',                         'require_assurance'),
      ('sec.log_assurance(text, text, text, text, uuid, jsonb)',    'log_assurance')
    ) v(sig, needle)
  loop
    if to_regprocedure(h.sig) is null then
      raise notice 'helper absent, skipped: %', h.sig;
      continue;
    end if;

    select count(distinct pg_get_userbyid(p.proowner)) into c
      from pg_proc p
      join pg_namespace nsp on nsp.oid = p.pronamespace
     where nsp.nspname in ('public','sec')
       and p.proname != h.needle
       and pg_get_functiondef(p.oid) ilike '%' || h.needle || '%';

    if c = 0 then
      raise notice 'no caller references %, skipped without a grant', h.needle;
      continue;
    end if;

    for r in
      select distinct pg_get_userbyid(p.proowner) as owner
        from pg_proc p
        join pg_namespace nsp on nsp.oid = p.pronamespace
       where nsp.nspname in ('public','sec')
         and p.proname != h.needle
         and pg_get_functiondef(p.oid) ilike '%' || h.needle || '%'
    loop
      execute format('grant execute on function %s to %I', to_regprocedure(h.sig), r.owner);
      raise notice 'granted % to %', h.sig, r.owner;
      n := n + 1;
    end loop;
  end loop;

  if n = 0 then
    raise exception 'no calling function owner found for any sec helper: stage stopped';
  end if;
end $$;

commit;

-- ============================================================================
-- NOT EXECUTED : shape of the narrowing step, needs the application route map.
-- For each function that only a server-to-server caller uses:
--   revoke execute on function public.<name>(<args>) from anon, authenticated;
-- Candidates from the saved export, to be confirmed before use:
--   export_all, book_slot_srv, attach_booking, push_drop, push_tick
-- Do not apply this block from a guess.
-- ============================================================================
