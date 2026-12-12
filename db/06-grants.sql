-- Moradak database schema export
-- Source: Supabase project uapxrroqnakmmagciebt (read-only export, no data rows, no secrets)
-- Generated from the live database catalog.

-- Privileges granted to database roles (owner role 'postgres' omitted: it owns the objects)

-- schema: public
grant REFERENCES, TRIGGER, TRUNCATE on table public.app_secrets to service_role;
grant REFERENCES, TRIGGER, TRUNCATE on table public.baby_messages to service_role;
grant REFERENCES, TRIGGER, TRUNCATE on table public.bookings to service_role;
grant REFERENCES, TRIGGER, TRUNCATE on table public.branches to service_role;
grant REFERENCES, TRIGGER, TRUNCATE on table public.clinics to service_role;
grant REFERENCES, TRIGGER, TRUNCATE on table public.family_links to service_role;
grant REFERENCES, TRIGGER, TRUNCATE on table public.geo_units to service_role;
grant INSERT, SELECT, UPDATE on table public.health_metrics to authenticated;
grant REFERENCES, TRIGGER, TRUNCATE on table public.health_metrics to service_role;
grant INSERT, SELECT, UPDATE on table public.health_reminders to authenticated;
grant REFERENCES, TRIGGER, TRUNCATE on table public.health_reminders to service_role;
grant REFERENCES, TRIGGER, TRUNCATE on table public.link_permissions to service_role;
grant REFERENCES, TRIGGER, TRUNCATE on table public.link_requests to service_role;
grant REFERENCES, TRIGGER, TRUNCATE on table public.memberships to service_role;
grant REFERENCES, TRIGGER, TRUNCATE on table public.migration_log to service_role;
grant REFERENCES, TRIGGER, TRUNCATE on table public.org_branches to service_role;
grant REFERENCES, TRIGGER, TRUNCATE on table public.organizations to service_role;
grant DELETE, INSERT, SELECT, UPDATE on table public.patient_health to authenticated;
grant REFERENCES, TRIGGER, TRUNCATE on table public.patient_health to service_role;
grant DELETE, INSERT, SELECT, UPDATE on table public.patient_meds to authenticated;
grant REFERENCES, TRIGGER, TRUNCATE on table public.patient_meds to service_role;
grant REFERENCES, TRIGGER, TRUNCATE on table public.patients to service_role;
grant REFERENCES, TRIGGER, TRUNCATE on table public.push_log to service_role;
grant DELETE, INSERT, SELECT, UPDATE on table public.push_subs to authenticated;
grant REFERENCES, TRIGGER, TRUNCATE on table public.push_subs to service_role;
grant REFERENCES, TRIGGER, TRUNCATE on table public.role_permissions to service_role;
grant REFERENCES, TRIGGER, TRUNCATE on table public.schedules to service_role;
grant REFERENCES, TRIGGER, TRUNCATE on table public.sessions to service_role;
grant REFERENCES, TRIGGER, TRUNCATE on table public.staff to service_role;
grant REFERENCES, TRIGGER, TRUNCATE on table public.tenant_audit_log to service_role;
grant INSERT, SELECT, UPDATE on table public.user_profiles to authenticated;
grant REFERENCES, TRIGGER, TRUNCATE on table public.user_profiles to service_role;

-- Routine privileges (schema level, to avoid overload ambiguity)
grant EXECUTE on all functions in schema public to PUBLIC;
grant EXECUTE on all functions in schema public to anon;
grant EXECUTE on all functions in schema public to authenticated;
grant EXECUTE on all functions in schema sec to PUBLIC;
