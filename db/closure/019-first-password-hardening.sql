-- ============================================================================
-- Moradak: Migration 019 : First-password hardening (design item R6)
-- ----------------------------------------------------------------------------
-- REVIEW-ONLY ARTIFACT. NOT APPLIED to any database. Not executed anywhere.
--
-- THE PROBLEM THIS CLOSES
--   public.admin_first_pw(p_user, p_new) sets the password of any staff row
--   whose password is still NULL, with no session and no permission, and it is
--   executable by PUBLIC. Anyone who knows a username that has never signed in
--   can claim it.
--
-- FUNCTIONS TOUCHED
--   REVOKE ONLY  public.admin_first_pw(text,text)   (body untouched)
--   CREATE       public.admin_first_pw(text,text,text)
--   No definition is replaced, so no snapshot is taken here.
--
-- WHAT THIS FILE DOES
--   1. Removes browser reachability of the old two-argument function: EXECUTE is
--      revoked from PUBLIC, anon and authenticated. service_role keeps it on
--      purpose: it is a server-side role, and removing it could break a
--      server-side use that is not visible from here. The function itself
--      stays, so an administrative or migration path can still use it.
--   2. Adds a three-argument version that requires a valid session, an AL2
--      assurance level for staff.password.bootstrap, and role super (D9: an
--      authorised AL2 administrator, no general exception).
--
-- COMPATIBILITY, STATED PLAINLY
--   The admin panel calls the two-argument function. After this migration that
--   call fails. Until the panel is changed to send a token, first-password
--   onboarding is done by an administrator, not by the person being onboarded.
--   This is the trade-off D9 accepts; it is listed as a decision because the
--   panel change is application work, not database work.
--
-- A ONE-TIME INVITATION FLOW IS NOT IMPLEMENTED
--   D9 allows a scoped single-use invitation as the alternative. It is a
--   separate mechanism with its own table, expiry and audit, and it is out of
--   scope here.
--
-- PRECONDITIONS: 011, 016 applied.
--
-- ROLLBACK (non-destructive)
--   drop function public.admin_first_pw(text,text,text);
--   grant execute on function public.admin_first_pw(text,text) to public;
--   No password and no staff row is touched.
-- ============================================================================

begin;

revoke execute on function public.admin_first_pw(text, text) from public;
revoke execute on function public.admin_first_pw(text, text) from anon;
revoke execute on function public.admin_first_pw(text, text) from authenticated;

create or replace function public.admin_first_pw(p_token text, p_user text, p_new text)
returns json
language plpgsql
security definer
set search_path to 'public', 'sec', 'extensions', 'pg_temp'
as $function$
declare me staff; v jsonb; n int;
begin
  me := _me(p_token);
  if me.id is null then perform pg_sleep(1.5); return json_build_object('ok',false,'error','auth'); end if;
  if me.role <> 'super' then return json_build_object('ok',false,'error','auth'); end if;
  v := sec.require_assurance('staff.password.bootstrap', p_token);
  if not coalesce((v->>'ok')::boolean, false) then
    perform sec.log_me(me,'denied_assurance','staff',me.id::text,null,
                       jsonb_build_object('operation','staff.password.bootstrap','reason',v->>'reason'));
    return json_build_object('ok',false,'error','assurance','reason',v->>'reason');
  end if;
  if length(coalesce(p_new,''))<10 then return json_build_object('ok',false,'error','short'); end if;
  update staff set pw_hash=crypt(p_new,gen_salt('bf'))
   where username=lower(btrim(coalesce(p_user,''))) and pw_hash is null;
  get diagnostics n=row_count;
  if n=0 then perform pg_sleep(1.5); end if;
  perform sec.log_me(me,'set_first_password','staff',lower(btrim(coalesce(p_user,''))),null,
                     jsonb_build_object('assurance',v->>'level'));
  return json_build_object('ok',n>0);
end $function$;

revoke all on function public.admin_first_pw(text, text, text) from public;
grant execute on function public.admin_first_pw(text, text, text) to anon, authenticated;

commit;

-- ============================================================================
-- END OF FILE. Nothing above was executed.
-- ============================================================================
