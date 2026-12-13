-- ============================================================================
-- Moradak: Migration 018 : RLS assurance for staff-sensitive reads/writes (R4)
-- ----------------------------------------------------------------------------
-- REVIEW-ONLY ARTIFACT. NOT APPLIED to any database. Not executed anywhere.
--
-- WHAT THIS FILE DOES
--   1. Creates public.has_perm_aal2(clinic, permission): the existing has_perm
--      plus a verified aal2 claim on the Supabase session.
--   2. Repoints the staff-sensitive policies at it.
--
-- WHAT IT DELIBERATELY DOES NOT TOUCH
--   Every policy whose condition is ownership of the row: own_health, own_meds,
--   health_metrics_own, health_reminders_own, own_push, up_sel/up_ins/up_upd,
--   rls_d_memberships_self, rls_d_orgs_member, rls_d_orgbranches_member,
--   rls_d_roleperms_read. Patients keep AL1 and ownership (D7).
--   The patient branch inside rls_d_bookings_sel and rls_d_patients_sel is kept
--   as an OR, at AL1, exactly as it is today.
--
-- SCOPE LIMIT, STATED
--   RLS can only see the Supabase session. It cannot see a staff application
--   token, so this file enforces assurance for the Supabase route only. Staff
--   operations that carry an application token are enforced by R3 inside the
--   wrapper, not here. Two routes, two mechanisms, one level definition.
--
-- PRECONDITIONS
--   * 014 applied (sessions carry assurance; not used here but same release).
--   * Every staff member who uses the table route has TOTP enrolled. Otherwise
--     this file removes their access. Verify before applying.
--
-- ROLLBACK (non-destructive)
--   Recreate the six policies exactly as they appear in db/05-policies.sql and
--   drop public.has_perm_aal2(uuid,text). Access returns to today's behaviour.
-- ============================================================================

begin;

create or replace function public.has_perm_aal2(p_clinic uuid, p_perm text)
returns boolean
language sql
stable
security definer
set search_path to ''
as $function$
  select coalesce((select auth.jwt()->>'aal'), '') = 'aal2'
     and public.has_perm(p_clinic, p_perm)
$function$;

revoke all on function public.has_perm_aal2(uuid, text) from public;
grant execute on function public.has_perm_aal2(uuid, text) to anon, authenticated, service_role;

-- staff-only update policies
drop policy if exists rls_d_clinics_upd on public.clinics;
create policy rls_d_clinics_upd on public.clinics as permissive for update to authenticated
  using (public.has_perm_aal2(id, 'manage_staff'::text))
  with check (public.has_perm_aal2(id, 'manage_staff'::text));

drop policy if exists rls_d_branches_upd on public.branches;
create policy rls_d_branches_upd on public.branches as permissive for update to authenticated
  using (public.has_perm_aal2(clinic_id, 'edit_schedule'::text))
  with check (public.has_perm_aal2(clinic_id, 'edit_schedule'::text));

drop policy if exists rls_d_schedules_upd on public.schedules;
create policy rls_d_schedules_upd on public.schedules as permissive for update to authenticated
  using (public.has_perm_aal2(clinic_id, 'edit_schedule'::text))
  with check (public.has_perm_aal2(clinic_id, 'edit_schedule'::text));

drop policy if exists rls_d_bookings_upd on public.bookings;
create policy rls_d_bookings_upd on public.bookings as permissive for update to authenticated
  using (public.has_perm_aal2(clinic_id, 'edit_bookings'::text))
  with check (public.has_perm_aal2(clinic_id, 'edit_bookings'::text));

drop policy if exists rls_d_linkreq_upd on public.link_requests;
create policy rls_d_linkreq_upd on public.link_requests as permissive for update to authenticated
  using (public.has_perm_aal2(clinic_id, 'edit_bookings'::text))
  with check (public.has_perm_aal2(clinic_id, 'edit_bookings'::text));

-- staff reads that expose patient data, patient-owner branch preserved at AL1
drop policy if exists rls_d_bookings_sel on public.bookings;
create policy rls_d_bookings_sel on public.bookings as permissive for select to authenticated
  using (public.has_perm_aal2(clinic_id, 'view_bookings'::text)
         OR (auth_user_id = ( SELECT auth.uid() AS uid)));

drop policy if exists rls_d_patients_sel on public.patients;
create policy rls_d_patients_sel on public.patients as permissive for select to authenticated
  using (public.has_perm_aal2(clinic_id, 'view_bookings'::text)
         OR (auth_user_id = ( SELECT auth.uid() AS uid)));

drop policy if exists rls_d_linkreq_sel on public.link_requests;
create policy rls_d_linkreq_sel on public.link_requests as permissive for select to authenticated
  using (((auth_user_id = ( SELECT auth.uid() AS uid)) OR public.has_perm_aal2(clinic_id, 'view_bookings'::text)));

drop policy if exists rls_d_clinics_sel on public.clinics;
create policy rls_d_clinics_sel on public.clinics as permissive for select to authenticated
  using (public.has_perm_aal2(id, 'view_bookings'::text));

drop policy if exists rls_d_branches_sel on public.branches;
create policy rls_d_branches_sel on public.branches as permissive for select to authenticated
  using (public.has_perm_aal2(clinic_id, 'view_bookings'::text));

drop policy if exists rls_d_schedules_sel on public.schedules;
create policy rls_d_schedules_sel on public.schedules as permissive for select to authenticated
  using (public.has_perm_aal2(clinic_id, 'view_bookings'::text));

commit;

-- ============================================================================
-- END OF FILE. Nothing above was executed.
-- ============================================================================
