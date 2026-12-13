# Moradak DB closure package (review only)

Draft SQL for the Moradak session-assurance and privilege closure work. **Nothing here has been applied to any database.** Do not run these files against Production or Staging without review and an explicit go-ahead.

## What is in this folder

Fourteen SQL files, numbered in the order they are meant to be reviewed and applied. Each file opens with a header that states its scope, what it deliberately does not do, and the gates or preconditions it assumes.

| File | Scope | Needs before it |
| --- | --- | --- |
| `000-preflight-readonly.sql` | Read-only catalog checks. Every statement is a SELECT. Produces the evidence the later stages are gated on. | nothing |
| `010-assurance-registry.sql` | Creates `sec.assurance_requirements` and its seed rows. No grants, no policies, no functions. | 000 |
| `011-audit-schema-foundation.sql` | Additive nullable columns on `sec.audit_log`. | 000 |
| `012-acl-registry-ownership.sql` | Creates the registry owner role if absent, verifies its attributes and memberships, transfers ownership of the registry table. | 010 |
| `013-session-revocation.sql` | Revocation columns on `public.sessions` and `public.staff`, `sec.revoke_sessions`, rewritten `public._me`. | 000 |
| `014-unified-session-assurance.sql` | Assurance columns on `public.sessions`, both session-minting functions rewritten. | 013 |
| `015-checker-role-and-acl.sql` | Checker role, `sec.v_session_assurance` view, checker's read access. | 012, 014 |
| `016-require-assurance.sql` | `sec.require_assurance`, its ACL, and the reference wrapper wiring. | 010, 015 |
| `017-audit-logging-calls.sql` | `sec.log_assurance` and its grants. | 011, 016 |
| `018-rls-assurance.sql` | `public.has_perm_aal2` and the staff-sensitive policies repointed at it. | 014 |
| `019-first-password-hardening.sql` | Replaces the two-argument first-password function with a three-argument one and removes browser reachability of the old one. | 011, 014 |
| `020-export-dual-condition.sql` | Adds a second condition to the full export. | 011, 014 |
| `021-acl-tightening.sql` | Routine privilege tightening across `public` and `sec`. Applied last: it is the only step whose blast radius is every route at once. | 010-020 |
| `099-acceptance-tests.sql` | Acceptance tests. Staging only, disposable staff accounts only. | all of the above |

The numeric order is the intended apply order. Where a file needs an earlier one, that dependency is the reason; `021` and `099` come last.

## Rules that apply to every file

- Review only. Not applied anywhere.
- `000` is read-only: SELECT statements only.
- `099` is Staging-only and is never run against Production.
- No file contains credentials, tokens, project references, patient data or staff data. Test inputs in `099` are read from session settings, not written as literals.
- A file that replaces an existing function definition snapshots the current definition and verifies it inside the same transaction; a mismatch aborts the file instead of applying it.
- Rolling back an applied file means restoring from that in-transaction snapshot, not from an exported file.
