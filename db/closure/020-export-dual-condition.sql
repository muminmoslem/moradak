-- ============================================================================
-- Moradak: Migration 020 : Dual condition on the full export (R7)
-- ----------------------------------------------------------------------------
-- REVIEW-ONLY ARTIFACT. NOT APPLIED to any database. Not executed anywhere.
--
-- THE PROBLEM THIS CLOSES
--   public.export_all(p_secret) returns every clinic, branch, schedule, staff
--   row and booking, and its only condition is a shared secret compared with
--   app_secrets. A secret that leaks is a full export.
--
-- FUNCTIONS TOUCHED
--   REVOKE ONLY  public.export_all(text)   (body untouched)
--   CREATE       public.export_all(text,text)
--   No definition is replaced, so no snapshot is taken here.
--
-- WHAT THIS FILE DOES
--   1. Revokes browser reachability of the one-argument function (PUBLIC, anon,
--      authenticated). service_role keeps it, because the consumer of this
--      function is not identified and may be a server-side caller using that
--      role. The function stays for a deliberate server-side call.
--      The new two-argument function is granted to anon and authenticated only
--      so the panel can reach it with its usual key; the secret, the AL2 level
--      and the super role inside are what protect it, not the grant.
--   2. Adds export_all(p_secret, p_token): the shared secret AND a staff session
--      at AL2 for platform.export_all, restricted to role super.
--
-- BLOCKER, NOT A DETAIL
--   Who calls export_all today is not established from the saved export or the
--   Worker source. If an automated consumer exists and it has no staff session,
--   this file breaks it. Resolve the consumer before applying; it is on the
--   decision list.
--
-- PRECONDITIONS: 011, 016 applied.
--
-- ROLLBACK (non-destructive)
--   drop function public.export_all(text,text);
--   grant execute on function public.export_all(text) to public;
-- ============================================================================

begin;

revoke execute on function public.export_all(text) from public;
revoke execute on function public.export_all(text) from anon;
revoke execute on function public.export_all(text) from authenticated;

create or replace function public.export_all(p_secret text, p_token text)
returns json
language plpgsql
security definer
set search_path to 'public', 'sec', 'extensions', 'pg_temp'
as $function$
declare me staff; chk jsonb;
begin
  if p_secret is distinct from (select v from app_secrets where k='book_secret') then
    return json_build_object('ok',false,'error','auth');
  end if;
  me := _me(p_token);
  if me.id is null or me.role <> 'super' then return json_build_object('ok',false,'error','auth'); end if;
  chk := sec.require_assurance('platform.export_all', p_token);
  if not coalesce((chk->>'ok')::boolean, false) then
    perform sec.log_me(me,'denied_assurance','export','all',null,
                       jsonb_build_object('operation','platform.export_all','reason',chk->>'reason'));
    return json_build_object('ok',false,'error','assurance','reason',chk->>'reason');
  end if;
  perform sec.log_me(me,'export_all','export','all',null,jsonb_build_object('assurance',chk->>'level'));
  return json_build_object('ok',true,'at',now(),
    'clinics',(select coalesce(json_agg(to_jsonb(c)),'[]'::json) from clinics c),
    'branches',(select coalesce(json_agg(to_jsonb(b)),'[]'::json) from branches b),
    'schedules',(select coalesce(json_agg(to_jsonb(s)),'[]'::json) from schedules s),
    'staff',(select coalesce(json_agg(to_jsonb(x)-'pw_hash'-'password_hash'),'[]'::json) from staff x),
    'bookings',(select coalesce(json_agg(to_jsonb(k)),'[]'::json) from bookings k));
end $function$;

revoke all on function public.export_all(text, text) from public;
grant execute on function public.export_all(text, text) to anon, authenticated, service_role;

commit;

-- ============================================================================
-- END OF FILE. Nothing above was executed.
-- ============================================================================
