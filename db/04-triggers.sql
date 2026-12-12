-- Moradak database schema export
-- Source: Supabase project uapxrroqnakmmagciebt (read-only export, no data rows, no secrets)
-- Generated from the live database catalog.

-- Triggers

-- schema: public
CREATE TRIGGER audit_row AFTER INSERT OR DELETE OR UPDATE ON public.bookings FOR EACH ROW EXECUTE FUNCTION sec.audit_trg();
CREATE TRIGGER trg_bookings_patient BEFORE INSERT ON public.bookings FOR EACH ROW EXECUTE FUNCTION bookings_patient_link();
CREATE TRIGGER audit_row AFTER INSERT OR DELETE OR UPDATE ON public.branches FOR EACH ROW EXECUTE FUNCTION sec.audit_trg();
CREATE TRIGGER audit_row AFTER INSERT OR DELETE OR UPDATE ON public.clinics FOR EACH ROW EXECUTE FUNCTION sec.audit_trg();
CREATE TRIGGER audit_row AFTER INSERT OR DELETE OR UPDATE ON public.geo_units FOR EACH ROW EXECUTE FUNCTION sec.audit_trg();
CREATE TRIGGER geo_search_t BEFORE INSERT OR UPDATE OF name_ar, name_en ON public.geo_units FOR EACH ROW EXECUTE FUNCTION geo_set_search();
CREATE TRIGGER audit_row AFTER INSERT OR DELETE OR UPDATE ON public.link_requests FOR EACH ROW EXECUTE FUNCTION sec.audit_trg();
CREATE TRIGGER cap_meds BEFORE INSERT ON public.patient_meds FOR EACH ROW EXECUTE FUNCTION cap_rows('30');
CREATE TRIGGER audit_row AFTER INSERT OR DELETE OR UPDATE ON public.patients FOR EACH ROW EXECUTE FUNCTION sec.audit_trg();
CREATE TRIGGER cap_push BEFORE INSERT ON public.push_subs FOR EACH ROW EXECUTE FUNCTION cap_rows('10');
CREATE TRIGGER audit_row AFTER INSERT OR DELETE OR UPDATE ON public.staff FOR EACH ROW EXECUTE FUNCTION sec.audit_trg();

-- schema: sec
CREATE TRIGGER audit_notrunc BEFORE TRUNCATE ON sec.audit_log FOR EACH STATEMENT EXECUTE FUNCTION sec.audit_block();
CREATE TRIGGER audit_noupd BEFORE DELETE OR UPDATE ON sec.audit_log FOR EACH ROW EXECUTE FUNCTION sec.audit_block();
