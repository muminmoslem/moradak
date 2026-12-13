-- ============================================================================
-- Moradak: Migration 010 : Assurance Requirements Registry  (design item R1)
-- ----------------------------------------------------------------------------
-- Phase 1 preparation. REVIEW-ONLY ARTIFACT.
-- NOT APPLIED to any database. Not executed against any server.
--
-- Scope of this file: CREATE TABLE in schema sec + seed rows only.
-- It deliberately contains NO grant, NO revoke, NO policy, NO default
-- privilege change, NO function, NO trigger, and no runtime write path.
--
-- What this file does NOT do, stated plainly:
--   * It does not restrict who can read the table. Exclusive read by the
--     assurance checker is an INTENDED property of a later step, not of this
--     migration, and it is not established here.
--   * It does not make a missing row deny anything. That is INTENDED behaviour
--     of the checker (R3), which does not exist yet. Today nothing reads this
--     table, so the migration is inert.
--
-- Design reference: Moradak Assurance Design (approved D1-D10), section 4 (R1).
-- Apply only after separate explicit staging approval, and after the
-- permission review described in the accompanying report is closed.
-- ============================================================================

begin;

create table sec.assurance_requirements (
  operation          text        not null,
  min_level          text        not null,
  scope              text        not null,
  is_observed        boolean     not null default true,
  design_ref         text,
  code_ref           text,
  requirement_note   text,
  created_at         timestamp with time zone not null default now(),
  updated_at         timestamp with time zone not null default now(),
  constraint assurance_requirements_pkey primary key (operation),
  constraint assurance_requirements_level_chk check (min_level in ('AL1', 'AL2')),
  constraint assurance_requirements_scope_chk check (scope in ('self', 'clinic', 'platform'))
);

comment on table sec.assurance_requirements is
  'Registry of logical operations and the minimum assurance level each is intended to require. Intended behaviour, to be implemented by the assurance checker (R3): a missing row denies rather than allows. That behaviour does not exist yet, and this migration does not restrict who may read the table.';

comment on column sec.assurance_requirements.operation is
  'Stable logical operation key. Never a function name, so renames do not break the registry.';

comment on column sec.assurance_requirements.min_level is
  'Minimum assurance level: AL1 = session that proved a password only; AL2 = session that additionally proved a second factor. There is intentionally no AL0 value: session-less paths are outside this registry.';

comment on column sec.assurance_requirements.scope is
  'self = the acting user acting on their own records; clinic = scoped to a clinic/organisation; platform = cross-clinic or platform-wide.';

comment on column sec.assurance_requirements.is_observed is
  'true = the operation is traceable to an object in the saved repository export. false = the operation is required by the approved design but no implementing object was found in that saved export; the row keeps the intended requirement explicit without claiming coverage.';

comment on column sec.assurance_requirements.code_ref is
  'Saved-export object that implements the operation (function or policy). NULL when no object was found.';

-- ----------------------------------------------------------------------------
-- Seed: operations traced to the approved design matrix and to saved code.
-- Levels: AL2 for staff/permission/clinic/export/audit administration;
--         AL1 for a user's own records and own password change.
-- ----------------------------------------------------------------------------

insert into sec.assurance_requirements
  (operation, min_level, scope, is_observed, design_ref, code_ref, requirement_note)
values
  ('staff.add',                 'AL2', 'clinic',   true,  'design s.3', 'public.admin_add_staff',
   'Adding a staff account.'),
  ('staff.update',              'AL2', 'clinic',   false, 'design s.3', null,
   'Required by the approved design. No implementing function found in the saved export.'),
  ('staff.disable',             'AL2', 'clinic',   false, 'design s.3', null,
   'Required by the approved design. No implementing function found in the saved export, and the saved staff table definition shows no active/disabled column (only a temporary lockout field). This describes saved export evidence, not the deployed schema.'),
  ('staff.password.change_self','AL1', 'self',     true,  'design s.3', 'public.admin_set_pw',
   'A staff member changing their own password with the current password.'),
  ('staff.password.bootstrap',  'AL2', 'platform', true,  'design s.3', 'public.admin_first_pw',
   'Administrative route only: an authorised AL2 administrator setting an initial password. A scoped single-use invitation is a separate mechanism, is outside this session registry, and is not implemented here.'),
  ('membership.role.change',    'AL2', 'platform', false, 'design s.3', null,
   'Hypothetical route: no application write path was observed in the saved export.'),
  ('permissions.map.read',      'AL1', 'platform', true,  'design s.3', 'policy rls_d_roleperms_read',
   'Reading the role/permission map. Low sensitivity: a static map, not personal data.'),
  ('clinic.add',                'AL2', 'platform', true,  'design s.3', 'public.admin_add_clinic',
   'Creating a clinic.'),
  ('branch.add',                'AL2', 'clinic',   true,  'design s.3', 'public.admin_add_branch',
   'Creating a branch inside a clinic.'),
  ('clinic.update',             'AL2', 'clinic',   true,  'design s.3', 'policy rls_d_clinics_upd',
   'Updating clinic records through the table path.'),
  ('clinic.toggle_listed',      'AL2', 'platform', true,  'design s.3', 'public.admin_toggle_clinic',
   'Listing or delisting a clinic.'),
  ('clinic.photo.set',          'AL2', 'clinic',   true,  'design s.3', 'public.admin_set_photo',
   'Replacing a clinic photo.'),
  ('staff.patients.read',       'AL2', 'clinic',   true,  'design s.3', 'public.admin_patients',
   'Staff reading patient records inside their clinic.'),
  ('booking.delete',            'AL2', 'clinic',   true,  'design s.3', 'public.admin_delete',
   'Deleting a booking from the administrative side.'),
  ('clinic.export',             'AL2', 'clinic',   true,  'design s.3', 'public.admin_export',
   'Exporting clinic booking data.'),
  ('platform.export_all',       'AL2', 'platform', true,  'design s.3', 'public.export_all',
   'Full data export. Design additionally requires the shared secret condition.'),
  ('audit.log.read',            'AL2', 'clinic',   true,  'design s.3', 'public.admin_audit',
   'Reading the audit log.'),
  ('patient.health.read_self',  'AL1', 'self',     true,  'design s.3', 'policy own_health',
   'A patient reading their own health records. Ownership is the control; no administrative second factor applies.'),
  ('patient.metrics.read_self', 'AL1', 'self',     true,  'design s.3', 'policy health_metrics_own',
   'A patient reading their own metrics and reminders. Ownership is the control.'),
  ('family.link.view',          'AL1', 'self',     true,  'design s.3', 'public.mrdk_family_view',
   'Reading shared family data through an active link with a per-item permission.');

commit;

-- ============================================================================
-- END OF FILE. Nothing above was executed.
-- Rollback is described in the review report and is not appended here, so that
-- no destructive statement can be run by accident.
-- ============================================================================
