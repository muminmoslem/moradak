-- Moradak database schema export
-- Source: Supabase project uapxrroqnakmmagciebt (read-only export, no data rows, no secrets)
-- Generated from the live database catalog.

-- Schemas
create schema if not exists sec;
create schema if not exists private_bak;
create schema if not exists zzbak;

-- Tables

create table private_bak.patient_health (
  snap timestamp with time zone,
  user_id uuid,
  mode text,
  last_period date,
  cycle_len integer,
  updated_at timestamp with time zone
);
create table private_bak.patient_meds (
  snap timestamp with time zone,
  id uuid,
  user_id uuid,
  name text,
  note text,
  times text[],
  taken text[],
  created_at timestamp with time zone
);
create table private_bak.snaps (
  taken_at timestamp with time zone not null default now()
);

create table public.app_secrets (
  k text not null,
  v text not null
);
create table public.baby_messages (
  id uuid not null default gen_random_uuid(),
  link_id uuid not null,
  sender_user_id uuid not null,
  body text not null,
  created_at timestamp with time zone not null default now(),
  delivered_at timestamp with time zone
);
create table public.bookings (
  id bigint generated always as identity not null,
  clinic_id uuid not null,
  branch_id uuid not null,
  patient_id uuid,
  name text not null,
  phone text not null,
  reason text,
  bdate date not null,
  btime time without time zone not null,
  status text not null default 'confirmed'::text,
  created_at timestamp with time zone not null default now(),
  auth_user_id uuid,
  followup_at timestamp with time zone,
  cancel_reason text,
  cancelled_by uuid,
  cancelled_at timestamp with time zone
);
create table public.branches (
  id uuid not null default gen_random_uuid(),
  clinic_id uuid not null,
  name text not null,
  address text,
  city text,
  gov_id text,
  markaz_id text,
  local_id text
);
create table public.clinics (
  id uuid not null default gen_random_uuid(),
  slug text not null,
  name text not null,
  doctor_name text not null,
  specialty text not null,
  city text not null,
  bio text,
  phone text not null,
  slot_minutes integer not null default 15,
  listed boolean not null default true,
  created_at timestamp with time zone not null default now(),
  photo text,
  photo_v bigint
);
create table public.family_links (
  id uuid not null default gen_random_uuid(),
  owner_user_id uuid not null,
  partner_user_id uuid,
  pair_kind text not null default 'spouse'::text,
  status text not null default 'pending'::text,
  invite_code text,
  invite_expires_at timestamp with time zone,
  created_at timestamp with time zone not null default now(),
  accepted_at timestamp with time zone,
  revoked_at timestamp with time zone,
  revoked_by uuid,
  notify_preview boolean not null default false
);
create table public.geo_units (
  id text not null,
  level smallint not null,
  parent_id text,
  name_ar text not null,
  name_en text,
  lat double precision,
  lon double precision,
  search text,
  source text not null default 'OCHA COD-AB'::text,
  created_at timestamp with time zone not null default now(),
  kind text,
  status text not null default 'active'::text
);
create table public.health_metrics (
  id uuid not null default gen_random_uuid(),
  user_id uuid not null,
  kind text not null,
  v1 numeric,
  v2 numeric,
  unit text,
  measured_at timestamp with time zone not null default now(),
  note text
);
create table public.health_reminders (
  id uuid not null default gen_random_uuid(),
  user_id uuid not null,
  kind text not null,
  title text not null,
  at_time time without time zone,
  cadence text,
  enabled boolean not null default true,
  last_done date,
  created_at timestamp with time zone not null default now()
);
create table public.link_permissions (
  link_id uuid not null,
  item text not null,
  allowed boolean not null default false,
  updated_at timestamp with time zone not null default now()
);
create table public.link_requests (
  id uuid not null default gen_random_uuid(),
  clinic_id uuid not null,
  patient_id uuid,
  email text not null,
  status text not null default 'pending'::text,
  created_at timestamp with time zone not null default now(),
  responded_at timestamp with time zone,
  auth_user_id uuid,
  phone text
);
create table public.memberships (
  id uuid not null default gen_random_uuid(),
  org_id uuid,
  staff_id uuid,
  auth_user_id uuid,
  role text not null,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now()
);
create table public.migration_log (
  id bigint generated always as identity not null,
  step text not null,
  applied_at timestamp with time zone not null default now(),
  checksum text
);
create table public.org_branches (
  id uuid not null default gen_random_uuid(),
  org_id uuid not null,
  clinic_id uuid not null,
  created_at timestamp with time zone not null default now()
);
create table public.organizations (
  id uuid not null default gen_random_uuid(),
  name text not null,
  legacy_clinic_id uuid,
  created_at timestamp with time zone not null default now()
);
create table public.patient_health (
  user_id uuid not null default auth.uid(),
  mode text not null,
  last_period date not null,
  cycle_len integer not null default 28,
  updated_at timestamp with time zone not null default now()
);
create table public.patient_meds (
  id uuid not null default gen_random_uuid(),
  user_id uuid not null default auth.uid(),
  name text not null,
  note text,
  times text[] not null,
  taken text[] not null default '{}'::text[],
  created_at timestamp with time zone not null default now()
);
create table public.patients (
  id uuid not null default gen_random_uuid(),
  auth_user_id uuid,
  name text,
  phone text,
  created_at timestamp with time zone not null default now(),
  clinic_id uuid
);
create table public.push_log (
  k text not null,
  at timestamp with time zone not null default now()
);
create table public.push_subs (
  id uuid not null default gen_random_uuid(),
  user_id uuid not null default auth.uid(),
  endpoint text not null,
  p256dh text not null,
  auth text not null,
  created_at timestamp with time zone not null default now()
);
create table public.role_permissions (
  role text not null,
  permission text not null
);
create table public.schedules (
  id uuid not null default gen_random_uuid(),
  clinic_id uuid not null,
  branch_id uuid not null,
  weekday integer not null,
  start_time time without time zone not null,
  end_time time without time zone not null
);
create table public.sessions (
  token_hash text not null,
  staff_id uuid not null,
  expires_at timestamp with time zone not null
);
create table public.staff (
  id uuid not null default gen_random_uuid(),
  username text not null,
  name text not null,
  role text not null,
  clinic_id uuid,
  pw_hash text,
  fails integer not null default 0,
  locked_until timestamp with time zone,
  totp_secret text,
  totp_pending text,
  totp_on boolean not null default false,
  totp_last bigint not null default 0,
  rec_codes text[] not null default '{}'::text[]
);
create table public.tenant_audit_log (
  id bigint generated always as identity not null,
  org_id uuid,
  actor text,
  action text not null,
  at timestamp with time zone not null default now(),
  meta jsonb
);
create table public.user_profiles (
  user_id uuid not null,
  gender text not null,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now(),
  full_name text,
  age integer,
  phone text,
  height_cm integer,
  marital text,
  pregnant boolean,
  onboarded_at timestamp with time zone,
  weight_goal numeric(5,1)
);

create table sec.audit_log (
  id bigint not null default nextval('sec.audit_log_id_seq'::regclass),
  at timestamp with time zone not null default now(),
  staff_id uuid,
  username text,
  role text,
  clinic_id uuid,
  op text not null,
  target_type text,
  target_id text,
  before jsonb,
  after jsonb
);

create table zzbak.bookings_20261205 (
  id bigint,
  clinic_id uuid,
  branch_id uuid,
  patient_id uuid,
  name text,
  phone text,
  reason text,
  bdate date,
  btime time without time zone,
  status text,
  created_at timestamp with time zone,
  auth_user_id uuid,
  followup_at timestamp with time zone,
  cancel_reason text,
  cancelled_by uuid,
  cancelled_at timestamp with time zone
);
create table zzbak.branches_20261205 (
  id uuid,
  clinic_id uuid,
  name text,
  address text,
  city text,
  gov_id text,
  markaz_id text,
  local_id text
);
create table zzbak.clinics_20261205 (
  id uuid,
  slug text,
  name text,
  doctor_name text,
  specialty text,
  city text,
  bio text,
  phone text,
  slot_minutes integer,
  listed boolean,
  created_at timestamp with time zone,
  photo text,
  photo_v bigint
);
create table zzbak.memberships_20261205 (
  id uuid,
  org_id uuid,
  staff_id uuid,
  auth_user_id uuid,
  role text,
  status text,
  created_at timestamp with time zone
);
create table zzbak.patients_20261205 (
  id uuid,
  auth_user_id uuid,
  name text,
  phone text,
  created_at timestamp with time zone,
  clinic_id uuid
);
create table zzbak.staff_20261205 (
  id uuid,
  username text,
  name text,
  role text,
  clinic_id uuid,
  pw_hash text,
  fails integer,
  locked_until timestamp with time zone,
  totp_secret text,
  totp_pending text,
  totp_on boolean,
  totp_last bigint,
  rec_codes text[]
);

-- Constraints

alter table only private_bak.snaps add constraint snaps_pkey PRIMARY KEY (taken_at);

alter table only public.app_secrets add constraint app_secrets_pkey PRIMARY KEY (k);
alter table only public.baby_messages add constraint baby_messages_body_check CHECK (((char_length(btrim(body)) >= 1) AND (char_length(btrim(body)) <= 100)));
alter table only public.baby_messages add constraint baby_messages_link_id_fkey FOREIGN KEY (link_id) REFERENCES family_links(id) ON DELETE CASCADE;
alter table only public.baby_messages add constraint baby_messages_pkey PRIMARY KEY (id);
alter table only public.baby_messages add constraint baby_messages_sender_user_id_fkey FOREIGN KEY (sender_user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table only public.bookings add constraint bookings_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES branches(id);
alter table only public.bookings add constraint bookings_cancel_reason_len CHECK (((cancel_reason IS NULL) OR (char_length(cancel_reason) <= 200)));
alter table only public.bookings add constraint bookings_clinic_id_fkey FOREIGN KEY (clinic_id) REFERENCES clinics(id) ON DELETE CASCADE;
alter table only public.bookings add constraint bookings_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES patients(id);
alter table only public.bookings add constraint bookings_pkey PRIMARY KEY (id);
alter table only public.branches add constraint branches_clinic_id_fkey FOREIGN KEY (clinic_id) REFERENCES clinics(id) ON DELETE CASCADE;
alter table only public.branches add constraint branches_gov_id_fkey FOREIGN KEY (gov_id) REFERENCES geo_units(id);
alter table only public.branches add constraint branches_local_id_fkey FOREIGN KEY (local_id) REFERENCES geo_units(id);
alter table only public.branches add constraint branches_markaz_id_fkey FOREIGN KEY (markaz_id) REFERENCES geo_units(id);
alter table only public.branches add constraint branches_pkey PRIMARY KEY (id);
alter table only public.clinics add constraint clinics_pkey PRIMARY KEY (id);
alter table only public.clinics add constraint clinics_slot_minutes_check CHECK (((slot_minutes >= 5) AND (slot_minutes <= 120)));
alter table only public.clinics add constraint clinics_slug_check CHECK ((slug ~ '^[a-z0-9-]{2,40}$'::text));
alter table only public.clinics add constraint clinics_slug_fmt CHECK ((slug ~ '^[a-z0-9-]{2,40}$'::text)) NOT VALID;
alter table only public.clinics add constraint clinics_slug_key UNIQUE (slug);
alter table only public.family_links add constraint family_links_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table only public.family_links add constraint family_links_partner_user_id_fkey FOREIGN KEY (partner_user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table only public.family_links add constraint family_links_pkey PRIMARY KEY (id);
alter table only public.family_links add constraint family_links_revoked_by_fkey FOREIGN KEY (revoked_by) REFERENCES auth.users(id);
alter table only public.family_links add constraint family_links_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'active'::text, 'revoked'::text])));
alter table only public.geo_units add constraint geo_units_check CHECK (((level = 1) = (parent_id IS NULL)));
alter table only public.geo_units add constraint geo_units_level_check CHECK (((level >= 1) AND (level <= 3)));
alter table only public.geo_units add constraint geo_units_parent_id_fkey FOREIGN KEY (parent_id) REFERENCES geo_units(id) ON DELETE RESTRICT;
alter table only public.geo_units add constraint geo_units_parent_id_name_ar_key UNIQUE (parent_id, name_ar);
alter table only public.geo_units add constraint geo_units_pkey PRIMARY KEY (id);
alter table only public.health_metrics add constraint health_metrics_kind_check CHECK ((kind = ANY (ARRAY['weight'::text, 'bp'::text, 'sleep'::text, 'water'::text])));
alter table only public.health_metrics add constraint health_metrics_pkey PRIMARY KEY (id);
alter table only public.health_metrics add constraint health_metrics_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table only public.health_reminders add constraint health_reminders_kind_check CHECK ((kind = ANY (ARRAY['med'::text, 'bp'::text, 'checkup'::text])));
alter table only public.health_reminders add constraint health_reminders_pkey PRIMARY KEY (id);
alter table only public.health_reminders add constraint health_reminders_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table only public.link_permissions add constraint link_permissions_item_check CHECK ((item = ANY (ARRAY['appointments'::text, 'pregnancy'::text, 'cycle'::text, 'reports'::text, 'baby_messages'::text])));
alter table only public.link_permissions add constraint link_permissions_link_id_fkey FOREIGN KEY (link_id) REFERENCES family_links(id) ON DELETE CASCADE;
alter table only public.link_permissions add constraint link_permissions_pkey PRIMARY KEY (link_id, item);
alter table only public.link_requests add constraint link_requests_clinic_id_fkey FOREIGN KEY (clinic_id) REFERENCES clinics(id) ON DELETE CASCADE;
alter table only public.link_requests add constraint link_requests_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE;
alter table only public.link_requests add constraint link_requests_pkey PRIMARY KEY (id);
alter table only public.memberships add constraint memberships_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id);
alter table only public.memberships add constraint memberships_pkey PRIMARY KEY (id);
alter table only public.memberships add constraint memberships_role_check CHECK ((role = ANY (ARRAY['owner'::text, 'doctor'::text, 'secretary'::text, 'admin'::text, 'platform_admin'::text])));
alter table only public.memberships add constraint memberships_staff_id_key UNIQUE (staff_id);
alter table only public.migration_log add constraint migration_log_pkey PRIMARY KEY (id);
alter table only public.org_branches add constraint org_branches_clinic_id_key UNIQUE (clinic_id);
alter table only public.org_branches add constraint org_branches_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id);
alter table only public.org_branches add constraint org_branches_pkey PRIMARY KEY (id);
alter table only public.organizations add constraint organizations_legacy_clinic_id_key UNIQUE (legacy_clinic_id);
alter table only public.organizations add constraint organizations_pkey PRIMARY KEY (id);
alter table only public.patient_health add constraint patient_health_cycle_len_check CHECK (((cycle_len >= 21) AND (cycle_len <= 45)));
alter table only public.patient_health add constraint patient_health_mode_check CHECK ((mode = ANY (ARRAY['cycle'::text, 'pregnancy'::text])));
alter table only public.patient_health add constraint patient_health_pkey PRIMARY KEY (user_id);
alter table only public.patient_health add constraint patient_health_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table only public.patient_meds add constraint patient_meds_name_check CHECK (((char_length(name) >= 1) AND (char_length(name) <= 60)));
alter table only public.patient_meds add constraint patient_meds_note_check CHECK (((note IS NULL) OR (char_length(note) <= 120)));
alter table only public.patient_meds add constraint patient_meds_pkey PRIMARY KEY (id);
alter table only public.patient_meds add constraint patient_meds_taken_check CHECK ((cardinality(taken) <= 60));
alter table only public.patient_meds add constraint patient_meds_times_check CHECK ((((cardinality(times) >= 1) AND (cardinality(times) <= 4)) AND (array_to_string(times, ','::text) ~ '^(([01][0-9]|2[0-3]):[0-5][0-9])(,([01][0-9]|2[0-3]):[0-5][0-9]){0,3}$'::text)));
alter table only public.patient_meds add constraint patient_meds_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table only public.patients add constraint patients_auth_user_id_key UNIQUE (auth_user_id);
alter table only public.patients add constraint patients_clinic_id_fkey FOREIGN KEY (clinic_id) REFERENCES clinics(id) ON DELETE CASCADE;
alter table only public.patients add constraint patients_pkey PRIMARY KEY (id);
alter table only public.push_log add constraint push_log_pkey PRIMARY KEY (k);
alter table only public.push_subs add constraint push_endpoint_host CHECK ((endpoint ~ '^https://(fcm\.googleapis\.com/|updates\.push\.services\.mozilla\.com/|[a-z0-9.-]+\.push\.apple\.com/|[a-z0-9.-]+\.notify\.windows\.com/)[A-Za-z0-9._~:/?#@!$&()*+,;=%-]+$'::text));
alter table only public.push_subs add constraint push_subs_auth_check CHECK (((char_length(auth) >= 10) AND (char_length(auth) <= 100)));
alter table only public.push_subs add constraint push_subs_endpoint_check CHECK (((char_length(endpoint) >= 20) AND (char_length(endpoint) <= 700)));
alter table only public.push_subs add constraint push_subs_endpoint_key UNIQUE (endpoint);
alter table only public.push_subs add constraint push_subs_p256dh_check CHECK (((char_length(p256dh) >= 20) AND (char_length(p256dh) <= 200)));
alter table only public.push_subs add constraint push_subs_pkey PRIMARY KEY (id);
alter table only public.push_subs add constraint push_subs_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table only public.role_permissions add constraint role_permissions_pkey PRIMARY KEY (role, permission);
alter table only public.schedules add constraint schedules_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES branches(id) ON DELETE CASCADE;
alter table only public.schedules add constraint schedules_check CHECK ((end_time > start_time));
alter table only public.schedules add constraint schedules_clinic_id_fkey FOREIGN KEY (clinic_id) REFERENCES clinics(id) ON DELETE CASCADE;
alter table only public.schedules add constraint schedules_pkey PRIMARY KEY (id);
alter table only public.schedules add constraint schedules_weekday_check CHECK (((weekday >= 0) AND (weekday <= 6)));
alter table only public.sessions add constraint sessions_pkey PRIMARY KEY (token_hash);
alter table only public.sessions add constraint sessions_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES staff(id) ON DELETE CASCADE;
alter table only public.staff add constraint staff_clinic_id_fkey FOREIGN KEY (clinic_id) REFERENCES clinics(id) ON DELETE CASCADE;
alter table only public.staff add constraint staff_pkey PRIMARY KEY (id);
alter table only public.staff add constraint staff_role_check CHECK ((role = ANY (ARRAY['super'::text, 'doctor'::text, 'secretary'::text])));
alter table only public.staff add constraint staff_username_key UNIQUE (username);
alter table only public.tenant_audit_log add constraint tenant_audit_log_pkey PRIMARY KEY (id);
alter table only public.user_profiles add constraint user_profiles_age_chk CHECK (((age IS NULL) OR ((age >= 10) AND (age <= 120))));
alter table only public.user_profiles add constraint user_profiles_gender_check CHECK ((gender = ANY (ARRAY['male'::text, 'female'::text])));
alter table only public.user_profiles add constraint user_profiles_goal_chk CHECK (((weight_goal IS NULL) OR ((weight_goal >= (20)::numeric) AND (weight_goal <= (300)::numeric))));
alter table only public.user_profiles add constraint user_profiles_height_chk CHECK (((height_cm IS NULL) OR ((height_cm >= 60) AND (height_cm <= 250))));
alter table only public.user_profiles add constraint user_profiles_marital_chk CHECK (((marital IS NULL) OR (marital = ANY (ARRAY['married'::text, 'single'::text]))));
alter table only public.user_profiles add constraint user_profiles_pkey PRIMARY KEY (user_id);
alter table only public.user_profiles add constraint user_profiles_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table only sec.audit_log add constraint audit_log_pkey PRIMARY KEY (id);

-- Indexes (excluding indexes that back a constraint above)

CREATE UNIQUE INDEX snaps_pkey ON private_bak.snaps USING btree (taken_at);

CREATE INDEX baby_messages_link_created_idx ON public.baby_messages USING btree (link_id, created_at DESC);
CREATE UNIQUE INDEX bookings_active_slot ON public.bookings USING btree (clinic_id, bdate, btime) WHERE (status <> 'cancelled'::text);
CREATE INDEX bookings_auth_user_idx ON public.bookings USING btree (auth_user_id) WHERE (auth_user_id IS NOT NULL);
CREATE UNIQUE INDEX bookings_slot_uniq ON public.bookings USING btree (clinic_id, branch_id, bdate, btime) WHERE (status IS DISTINCT FROM 'cancelled'::text);
CREATE UNIQUE INDEX family_links_code_uniq ON public.family_links USING btree (invite_code) WHERE (invite_code IS NOT NULL);
CREATE UNIQUE INDEX family_links_one_spouse_owner ON public.family_links USING btree (owner_user_id) WHERE ((status = ANY (ARRAY['pending'::text, 'active'::text])) AND (pair_kind = 'spouse'::text));
CREATE UNIQUE INDEX family_links_one_spouse_partner ON public.family_links USING btree (partner_user_id) WHERE ((status = ANY (ARRAY['pending'::text, 'active'::text])) AND (pair_kind = 'spouse'::text) AND (partner_user_id IS NOT NULL));
CREATE INDEX family_links_owner_idx ON public.family_links USING btree (owner_user_id);
CREATE UNIQUE INDEX geo_gov_name ON public.geo_units USING btree (name_ar) WHERE (parent_id IS NULL);
CREATE INDEX geo_parent ON public.geo_units USING btree (parent_id);
CREATE INDEX health_metrics_user_kind_idx ON public.health_metrics USING btree (user_id, kind, measured_at DESC);
CREATE INDEX health_reminders_user_idx ON public.health_reminders USING btree (user_id);
CREATE INDEX link_requests_email_idx ON public.link_requests USING btree (lower(email), status);
CREATE UNIQUE INDEX memberships_auth_user_id_uidx ON public.memberships USING btree (auth_user_id) WHERE (auth_user_id IS NOT NULL);
CREATE INDEX patient_meds_user ON public.patient_meds USING btree (user_id);
CREATE INDEX patients_clinic_name_idx ON public.patients USING btree (clinic_id, name);
CREATE UNIQUE INDEX patients_clinic_phone_uidx ON public.patients USING btree (clinic_id, phone);

CREATE INDEX audit_log_clinic_at ON sec.audit_log USING btree (clinic_id, at DESC);
CREATE UNIQUE INDEX audit_log_pkey ON sec.audit_log USING btree (id);

-- Row level security
alter table private_bak.patient_health enable row level security;
alter table private_bak.patient_meds enable row level security;
alter table private_bak.snaps enable row level security;
alter table public.app_secrets enable row level security;
alter table public.baby_messages enable row level security;
alter table public.bookings enable row level security;
alter table public.branches enable row level security;
alter table public.clinics enable row level security;
alter table public.family_links enable row level security;
alter table public.geo_units enable row level security;
alter table public.health_metrics enable row level security;
alter table public.health_reminders enable row level security;
alter table public.link_permissions enable row level security;
alter table public.link_requests enable row level security;
alter table public.memberships enable row level security;
alter table public.migration_log enable row level security;
alter table public.org_branches enable row level security;
alter table public.organizations enable row level security;
alter table public.patient_health enable row level security;
alter table public.patient_health force row level security;
alter table public.patient_meds enable row level security;
alter table public.patient_meds force row level security;
alter table public.patients enable row level security;
alter table public.push_log enable row level security;
alter table public.push_subs enable row level security;
alter table public.push_subs force row level security;
alter table public.role_permissions enable row level security;
alter table public.schedules enable row level security;
alter table public.sessions enable row level security;
alter table public.staff enable row level security;
alter table public.tenant_audit_log enable row level security;
alter table public.user_profiles enable row level security;
alter table sec.audit_log enable row level security;
alter table zzbak.bookings_20261205 enable row level security;
alter table zzbak.branches_20261205 enable row level security;
alter table zzbak.clinics_20261205 enable row level security;
alter table zzbak.memberships_20261205 enable row level security;
alter table zzbak.patients_20261205 enable row level security;
alter table zzbak.staff_20261205 enable row level security;

-- Table comments
comment on table public.family_links is 'mrdk family link between two accounts; all access through security-definer RPC only (RLS enabled, no direct policies)';
comment on table public.link_permissions is 'mrdk per-item sharing consent, one row per item, default false; written only by the owner (her) via RPC';
comment on table public.baby_messages is 'mrdk cute messages she sends to her linked partner; max 3 per Cairo day enforced in RPC';
comment on table public.health_metrics is 'mrdk men''s-health self-tracking (weight/bp/sleep/water), own rows only';
comment on table public.health_reminders is 'mrdk self reminders (med/bp/checkup), own rows only';
