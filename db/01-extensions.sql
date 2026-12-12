-- Installed extensions on the live project (Supabase project uapxrroqnakmmagciebt).
-- Names, schemas and versions are exactly what the database reports.
-- On Supabase, install these from Dashboard > Database > Extensions.

-- pg_cron 1.6.4 -> schema pg_catalog (managed by Supabase: enable it from Dashboard > Database > Extensions)
-- create extension if not exists "pg_cron";

-- pg_net 0.20.4 -> schema public
create extension if not exists "pg_net" with schema public;

-- pg_stat_statements 1.11 -> schema extensions
create extension if not exists "pg_stat_statements" with schema extensions;

-- pgcrypto 1.3 -> schema extensions
create extension if not exists "pgcrypto" with schema extensions;

-- plpgsql 1.0 (installed in pg_catalog; built in, no action needed)

-- supabase_vault 0.3.2 -> schema vault (managed by Supabase)
-- create extension if not exists "supabase_vault" with schema vault;

-- uuid-ossp 1.1 -> schema extensions
create extension if not exists "uuid-ossp" with schema extensions;
