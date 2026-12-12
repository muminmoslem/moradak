-- Moradak database schema export
-- Source: Supabase project uapxrroqnakmmagciebt (read-only export, no data rows, no secrets)
-- Generated from the live database catalog.

-- Row level security policies
create policy rls_d_bookings_sel on public.bookings as permissive for select to authenticated
  using ((has_perm(clinic_id, 'view_bookings'::text) OR (auth_user_id = ( SELECT auth.uid() AS uid))));
create policy rls_d_bookings_upd on public.bookings as permissive for update to authenticated
  using (has_perm(clinic_id, 'edit_bookings'::text))
  with check (has_perm(clinic_id, 'edit_bookings'::text));
create policy rls_d_branches_sel on public.branches as permissive for select to authenticated
  using (has_perm(clinic_id, 'view_bookings'::text));
create policy rls_d_branches_upd on public.branches as permissive for update to authenticated
  using (has_perm(clinic_id, 'edit_schedule'::text))
  with check (has_perm(clinic_id, 'edit_schedule'::text));
create policy rls_d_clinics_sel on public.clinics as permissive for select to authenticated
  using (has_perm(id, 'view_bookings'::text));
create policy rls_d_clinics_upd on public.clinics as permissive for update to authenticated
  using (has_perm(id, 'manage_staff'::text))
  with check (has_perm(id, 'manage_staff'::text));
create policy health_metrics_own on public.health_metrics as permissive for all to authenticated
  using ((user_id = auth.uid()))
  with check ((user_id = auth.uid()));
create policy health_reminders_own on public.health_reminders as permissive for all to authenticated
  using ((user_id = auth.uid()))
  with check ((user_id = auth.uid()));
create policy rls_d_linkreq_sel on public.link_requests as permissive for select to authenticated
  using (((auth_user_id = ( SELECT auth.uid() AS uid)) OR has_perm(clinic_id, 'view_bookings'::text)));
create policy rls_d_linkreq_upd on public.link_requests as permissive for update to authenticated
  using (has_perm(clinic_id, 'edit_bookings'::text))
  with check (has_perm(clinic_id, 'edit_bookings'::text));
create policy rls_d_memberships_self on public.memberships as permissive for select to authenticated
  using ((auth_user_id = ( SELECT auth.uid() AS uid)));
create policy rls_d_orgbranches_member on public.org_branches as permissive for select to authenticated
  using ((EXISTS ( SELECT 1
   FROM memberships m
  WHERE ((m.org_id = org_branches.org_id) AND (m.auth_user_id = ( SELECT auth.uid() AS uid)) AND (m.status = 'active'::text)))));
create policy rls_d_orgs_member on public.organizations as permissive for select to authenticated
  using ((EXISTS ( SELECT 1
   FROM memberships m
  WHERE ((m.org_id = organizations.id) AND (m.auth_user_id = ( SELECT auth.uid() AS uid)) AND (m.status = 'active'::text)))));
create policy own_health on public.patient_health as permissive for all to authenticated
  using ((user_id = auth.uid()))
  with check ((user_id = auth.uid()));
create policy own_meds on public.patient_meds as permissive for all to authenticated
  using ((user_id = auth.uid()))
  with check ((user_id = auth.uid()));
create policy rls_d_patients_sel on public.patients as permissive for select to authenticated
  using (((auth_user_id = ( SELECT auth.uid() AS uid)) OR has_perm(clinic_id, 'view_bookings'::text)));
create policy own_push on public.push_subs as permissive for all to authenticated
  using ((user_id = auth.uid()))
  with check ((user_id = auth.uid()));
create policy rls_d_roleperms_read on public.role_permissions as permissive for select to authenticated
  using (true);
create policy rls_d_schedules_sel on public.schedules as permissive for select to authenticated
  using (has_perm(clinic_id, 'view_bookings'::text));
create policy rls_d_schedules_upd on public.schedules as permissive for update to authenticated
  using (has_perm(clinic_id, 'edit_schedule'::text))
  with check (has_perm(clinic_id, 'edit_schedule'::text));
create policy up_ins on public.user_profiles as permissive for insert to public
  with check ((user_id = auth.uid()));
create policy up_sel on public.user_profiles as permissive for select to public
  using ((user_id = auth.uid()));
create policy up_upd on public.user_profiles as permissive for update to public
  using ((user_id = auth.uid()))
  with check ((user_id = auth.uid()));
