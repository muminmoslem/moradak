-- Moradak database schema export
-- Source: Supabase project uapxrroqnakmmagciebt (read-only export, no data rows, no secrets)
-- Generated from the live database catalog.

-- Function definitions (pg_get_functiondef output, verbatim)

-- schema: private_bak

CREATE OR REPLACE FUNCTION private_bak.cols(p_tbl text)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'information_schema'
AS $function$
select string_agg(quote_ident(a.column_name),',' order by a.ordinal_position) from information_schema.columns a join information_schema.columns b on b.table_schema='private_bak' and b.table_name=p_tbl and b.column_name=a.column_name where a.table_schema='public' and a.table_name=p_tbl $function$

CREATE OR REPLACE FUNCTION private_bak.restore_missing(p_snap timestamp with time zone)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private_bak', 'pg_temp'
AS $function$
declare c text; x text; n int; res text := ''; begin
if not exists(select 1 from private_bak.snaps where taken_at=p_snap) then return 'no such snapshot'; end if;
foreach x in array array['patient_health','patient_meds'] loop c := private_bak.cols(x);
 execute format('insert into public.%I(%s) select %s from private_bak.%I where snap=$1 on conflict do nothing',x,c,c,x) using p_snap;
 get diagnostics n=row_count; res := res||x||'='||n||' '; end loop; return res; end $function$

CREATE OR REPLACE FUNCTION private_bak.take()
 RETURNS timestamp with time zone
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private_bak', 'pg_temp'
AS $function$
declare t timestamptz := now(); c text; x text; begin
insert into private_bak.snaps(taken_at) values(t);
foreach x in array array['patient_health','patient_meds'] loop c := private_bak.cols(x);
 execute format('insert into private_bak.%I(snap,%s) select $1,%s from public.%I',x,c,c,x) using t;
 execute format('delete from private_bak.%I where snap < now()-interval ''7 days''',x); end loop;
delete from private_bak.snaps where taken_at < now()-interval '7 days';
return t; end $function$

-- schema: public

CREATE OR REPLACE FUNCTION public._me(p_token text)
 RETURNS staff
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare r public.staff; begin
 select st.* into r from sessions s join staff st on st.id=s.staff_id where s.token_hash=encode(digest(coalesce(p_token,''),'sha256'),'hex') and s.expires_at>now();
 if r.id is not null then perform set_config('app.staff', r.id::text, true); end if; return r; end $function$

CREATE OR REPLACE FUNCTION public.admin_2fa_begin(p_token text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'sec', 'extensions', 'pg_temp'
AS $function$
declare me staff; s text; begin me:=_me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
 if me.totp_on then return json_build_object('ok',false,'error','already'); end if;
 s := sec.b32gen(); update staff set totp_pending=s where id=me.id;
 return json_build_object('ok',true,'secret',s,'uri','otpauth://totp/Moradak:'||me.username||'?secret='||s||'&issuer=Moradak&digits=6&period=30'); end $function$

CREATE OR REPLACE FUNCTION public.admin_2fa_confirm(p_token text, p_code text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'sec', 'extensions', 'pg_temp'
AS $function$
declare me staff; m bigint; codes text[] := '{}'; hs text[] := '{}'; i int; c text;
begin me:=_me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
 if me.totp_on or me.totp_pending is null then return json_build_object('ok',false,'error','state'); end if;
 m := sec.totp_match(me.totp_pending,p_code,0); if m is null then perform pg_sleep(1); return json_build_object('ok',false,'error','code'); end if;
 for i in 1..8 loop c := encode(gen_random_bytes(5),'hex'); codes := codes||c; hs := hs||encode(digest(c,'sha256'),'hex'); end loop;
 update staff set totp_secret=totp_pending, totp_pending=null, totp_on=true, totp_last=m, rec_codes=hs where id=me.id;
 perform sec.log_me(me,'enable_2fa','staff',me.id::text,null,null);
 return json_build_object('ok',true,'recovery',codes); end $function$

CREATE OR REPLACE FUNCTION public.admin_2fa_reset(p_token text, p_username text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'sec', 'extensions', 'pg_temp'
AS $function$
declare me staff; t staff; begin me:=_me(p_token); if me.id is null or me.role<>'super' then return json_build_object('ok',false,'error','auth'); end if;
 select * into t from staff where username=lower(btrim(coalesce(p_username,''))); if t.id is null then return json_build_object('ok',false,'error','notfound'); end if;
 update staff set totp_secret=null,totp_pending=null,totp_on=false,totp_last=0,rec_codes='{}' where id=t.id; delete from sessions where staff_id=t.id;
 perform sec.log_me(me,'reset_2fa','staff',t.id::text,null,null); return json_build_object('ok',true); end $function$

CREATE OR REPLACE FUNCTION public.admin_2fa_status(p_token text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'sec', 'extensions', 'pg_temp'
AS $function$
declare me staff; begin me:=_me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if; return json_build_object('ok',true,'on',me.totp_on,'role',me.role,'rec_left',coalesce(array_length(me.rec_codes,1),0)); end $function$

CREATE OR REPLACE FUNCTION public.admin_add_branch(p_token text, p_clinic uuid, p_name text, p_addr text, p_days json)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff; bid uuid; x json; cty text; nb int;
begin
  me := _me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
  if me.role<>'super' and (me.role<>'doctor' or me.clinic_id is distinct from p_clinic) then return json_build_object('ok',false,'error','auth'); end if;
  if length(btrim(coalesce(p_name,'')))<2 or length(p_name)>60 or length(coalesce(p_addr,''))>200 or json_typeof(p_days)<>'array' or json_array_length(p_days)=0 then return json_build_object('ok',false,'error','input'); end if;
  select count(*) into nb from branches where clinic_id=p_clinic; if nb>=10 then return json_build_object('ok',false,'error','limit'); end if;
  for x in select * from json_array_elements(p_days) loop
    if (x->>'d')::int not between 0 and 6 or (x->>'e')::time<=(x->>'s')::time then return json_build_object('ok',false,'error','input'); end if;
  end loop;
  select city into cty from clinics where id=p_clinic;
  insert into branches(clinic_id,name,address,city) values(p_clinic,btrim(p_name),btrim(p_addr),cty) returning id into bid;
  for x in select * from json_array_elements(p_days) loop
    insert into schedules(clinic_id,branch_id,weekday,start_time,end_time) values(p_clinic,bid,(x->>'d')::int,(x->>'s')::time,(x->>'e')::time);
  end loop;
  return json_build_object('ok',true,'id',bid);
exception when others then return json_build_object('ok',false,'error','input');
end $function$

CREATE OR REPLACE FUNCTION public.admin_add_clinic(p_token text, p_slug text, p_name text, p_doctor text, p_spec text, p_city text, p_bio text, p_phone text, p_slot integer, p_branch text, p_addr text, p_days integer[], p_start text, p_end text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff; cid uuid; bid uuid; d int;
begin
  me := _me(p_token); if me.id is null or me.role<>'super' then return json_build_object('ok',false,'error','auth'); end if;
  insert into clinics(slug,name,doctor_name,specialty,city,bio,phone,slot_minutes) values(lower(p_slug),p_name,p_doctor,p_spec,p_city,p_bio,p_phone,coalesce(p_slot,15)) returning id into cid;
  insert into branches(clinic_id,name,address,city) values(cid,p_branch,p_addr,p_city) returning id into bid;
  foreach d in array p_days loop insert into schedules(clinic_id,branch_id,weekday,start_time,end_time) values(cid,bid,d,p_start::time,p_end::time); end loop;
  return json_build_object('ok',true,'id',cid);
exception when unique_violation then return json_build_object('ok',false,'error','exists');
        when others then return json_build_object('ok',false,'error','input');
end $function$

CREATE OR REPLACE FUNCTION public.admin_add_staff(p_token text, p_user text, p_pw text, p_name text, p_role text, p_clinic uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff;
begin
  me := _me(p_token); if me.id is null or me.role<>'super' then return json_build_object('ok',false,'error','auth'); end if;
  if p_role not in ('doctor','secretary') or length(coalesce(p_pw,''))<10 or length(btrim(coalesce(p_user,'')))<3 then return json_build_object('ok',false,'error','input'); end if;
  insert into staff(username,name,role,clinic_id,pw_hash) values(lower(btrim(p_user)),p_name,p_role,p_clinic,crypt(p_pw,gen_salt('bf')));
  return json_build_object('ok',true);
exception when unique_violation then return json_build_object('ok',false,'error','exists');
end $function$

CREATE OR REPLACE FUNCTION public.admin_audit(p_token text, p_clinic uuid, p_limit integer DEFAULT 100)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'sec', 'extensions', 'pg_temp'
AS $function$
declare me staff; cid uuid; begin me := _me(p_token); if me.id is null or me.role not in ('super','doctor') then return json_build_object('ok',false,'error','auth'); end if;
 cid := case when me.role='super' then p_clinic else me.clinic_id end;
 return json_build_object('ok',true,'rows',(select coalesce(json_agg(x),'[]'::json) from (select id,at,username,role,op,target_type,target_id,before,after,clinic_id from sec.audit_log where (cid is null or clinic_id=cid) order by id desc limit least(greatest(coalesce(p_limit,100),1),300)) x)); end $function$

CREATE OR REPLACE FUNCTION public.admin_book(p_token text, p_clinic uuid, p_branch uuid, p_name text, p_phone text, p_reason text, p_date date, p_time text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff;
begin
  me := _me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
  if me.role<>'super' and me.clinic_id is distinct from p_clinic then return json_build_object('ok',false,'error','auth'); end if;
  return book_slot(p_clinic,p_branch,p_name,p_phone,p_reason,p_date,p_time);
end $function$

CREATE OR REPLACE FUNCTION public.admin_bookings(p_token text, p_clinic uuid, p_from date)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff;
begin
  me := _me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
  if me.role<>'super' and me.clinic_id is distinct from p_clinic then return json_build_object('ok',false,'error','auth'); end if;
  return json_build_object('ok',true,'rows',(select coalesce(json_agg(json_build_object('status',b.status,'cancel_reason',b.cancel_reason,'id',b.id,'name',b.name,'phone',b.phone,'reason',b.reason,'date',b.bdate,'time',to_char(b.btime,'HH24:MI'),'branch',br.name) order by b.bdate,b.btime),'[]'::json)
    from bookings b join branches br on br.id=b.branch_id where b.clinic_id=p_clinic and b.bdate>=p_from));
end $function$

CREATE OR REPLACE FUNCTION public.admin_branch_geo(p_token text, p_clinic uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff;
begin
  me := _me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
  if me.role<>'super' and me.clinic_id is distinct from p_clinic then return json_build_object('ok',false,'error','auth'); end if;
  return json_build_object('ok',true,'branches',(select coalesce(json_agg(json_build_object('id',b.id,'name',b.name,'gov_id',b.gov_id,'markaz_id',b.markaz_id,'local_id',b.local_id)),'[]'::json) from branches b where b.clinic_id=p_clinic));
end $function$

CREATE OR REPLACE FUNCTION public.admin_cancel_booking(p_token text, p_id bigint, p_reason text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff; b bookings; rs text := btrim(coalesce(p_reason,''));
begin me := _me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
 select * into b from bookings where id=p_id; if b.id is null then return json_build_object('ok',false,'error','notfound'); end if;
 if me.role<>'super' and me.clinic_id is distinct from b.clinic_id then return json_build_object('ok',false,'error','auth'); end if;
 if char_length(rs)<3 or char_length(rs)>200 then return json_build_object('ok',false,'error','reason'); end if;
 if b.status='cancelled' then return json_build_object('ok',false,'error','already'); end if;
 update bookings set status='cancelled', cancel_reason=rs, cancelled_by=me.id, cancelled_at=now() where id=p_id;
 return json_build_object('ok',true); end $function$

CREATE OR REPLACE FUNCTION public.admin_clinics(p_token text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff;
begin
  me := _me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
  return json_build_object('ok',true,'role',me.role,'name',me.name,'clinics',(
    select coalesce(json_agg(json_build_object('id',c.id,'slug',c.slug,'name',c.name,'doctor_name',c.doctor_name,'specialty',c.specialty,'city',c.city,'phone',c.phone,'slot_minutes',c.slot_minutes,'listed',c.listed,
      'branches',(select coalesce(json_agg(json_build_object('id',b.id,'name',b.name)),'[]'::json) from branches b where b.clinic_id=c.id)) order by c.name),'[]'::json)
    from clinics c where me.role='super' or c.id=me.clinic_id));
end $function$

CREATE OR REPLACE FUNCTION public.admin_delete(p_token text, p_id bigint)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff; n int;
begin
  me := _me(p_token); if me.id is null or me.role<>'super' then return json_build_object('ok',false,'error','auth'); end if;
  delete from bookings where id=p_id and (me.role='super' or clinic_id=me.clinic_id);
  get diagnostics n=row_count; return json_build_object('ok',n>0);
end $function$

CREATE OR REPLACE FUNCTION public.admin_edit_booking(p_token text, p_id bigint, p_name text, p_phone text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff; b bookings; nm text; ph text; other uuid;
begin
  me := _me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
  select * into b from bookings where id=p_id;
  if b.id is null then return json_build_object('ok',false,'error','notfound'); end if; if b.status='cancelled' then return json_build_object('ok',false,'error','cancelled'); end if;
  if me.role<>'super' and me.clinic_id is distinct from b.clinic_id then return json_build_object('ok',false,'error','auth'); end if;
  nm := btrim(coalesce(p_name,''));
  if char_length(nm) < 2 or char_length(nm) > 60 then return json_build_object('ok',false,'error','name'); end if;
  ph := regexp_replace(btrim(coalesce(p_phone,'')),'[^0-9+]','','g');
  if ph like '+20%' then ph := '0'||substr(ph,4);
  elsif ph like '0020%' then ph := '0'||substr(ph,5);
  elsif ph like '20%' and length(ph)=12 then ph := '0'||substr(ph,3);
  end if;
  if ph !~ '^01[0-9]{9}$' then return json_build_object('ok',false,'error','phone'); end if;
  if b.patient_id is not null then
    select id into other from patients where clinic_id=b.clinic_id and phone=ph and id<>b.patient_id;
    if other is not null then
      update patients set name=nm where id=other;
      update bookings set patient_id=other where id=p_id;
    else
      begin
        update patients set name=nm, phone=ph where id=b.patient_id;
      exception when unique_violation then null;
      end;
    end if;
  end if;
  update bookings set name=nm, phone=ph where id=p_id;
  return json_build_object('ok',true);
end $function$

CREATE OR REPLACE FUNCTION public.admin_export(p_token text, p_clinic uuid, p_from date, p_to date, p_branch uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff; cid uuid;
begin
  me := _me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
  if me.role='super' then cid := p_clinic; else cid := me.clinic_id; end if;
  if p_from is null or p_to is null or p_to < p_from or p_to - p_from > 366 then return json_build_object('ok',false,'error','range'); end if;
  perform sec.log_me(me,'export','clinic',coalesce(cid::text,'all'),null,jsonb_build_object('from',p_from,'to',p_to)); return json_build_object('ok',true,'rows',(select coalesce(json_agg(json_build_object('ref','MR-'||lpad(b.id::text,6,'0'),'clinic',c.name,'name',b.name,'phone',b.phone,'reason',b.reason,'date',b.bdate,'time',to_char(b.btime,'HH24:MI'),'branch',br.name) order by b.bdate,b.btime),'[]'::json)
    from bookings b join branches br on br.id=b.branch_id join clinics c on c.id=b.clinic_id
    where (cid is null or b.clinic_id=cid) and b.status<>'cancelled' and b.bdate between p_from and p_to and (p_branch is null or b.branch_id=p_branch)));
end $function$

CREATE OR REPLACE FUNCTION public.admin_first_pw(p_user text, p_new text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare n int;
begin
  if length(coalesce(p_new,''))<10 then return json_build_object('ok',false,'error','short'); end if;
  update staff set pw_hash=crypt(p_new,gen_salt('bf')) where username=lower(btrim(coalesce(p_user,''))) and pw_hash is null;
  get diagnostics n=row_count; if n=0 then perform pg_sleep(1.5); end if;
  return json_build_object('ok',n>0);
end $function$

CREATE OR REPLACE FUNCTION public.admin_followup_mark(p_token text, p_id bigint, p_done boolean)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff; b bookings;
begin me := _me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
select * into b from bookings where id=p_id; if b.id is null then return json_build_object('ok',false,'error','notfound'); end if;
if me.role not in ('super','doctor') or (me.role<>'super' and me.clinic_id is distinct from b.clinic_id) then return json_build_object('ok',false,'error','auth'); end if;
update bookings set followup_at=case when p_done then coalesce(followup_at,now()) else null end where id=p_id;
return json_build_object('ok',true); end $function$

CREATE OR REPLACE FUNCTION public.admin_followups(p_token text, p_clinic uuid, p_days integer DEFAULT 7)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff; nowc timestamp := (now() at time zone 'Africa/Cairo'); d int := least(greatest(coalesce(p_days,7),1),30);
begin me := _me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
if me.role not in ('super','doctor') or (me.role<>'super' and me.clinic_id is distinct from p_clinic) then return json_build_object('ok',false,'error','auth'); end if;
return json_build_object('ok',true,'rows',(select coalesce(json_agg(json_build_object('id',b.id,'name',b.name,'phone',b.phone,'date',b.bdate,'time',to_char(b.btime,'HH24:MI'),'branch',br.name,'done',b.followup_at is not null) order by (b.followup_at is not null), b.bdate desc, b.btime desc),'[]'::json)
 from bookings b join branches br on br.id=b.branch_id where b.clinic_id=p_clinic and b.status not ilike '%cancel%' and (b.bdate+b.btime)<=nowc and b.bdate>=nowc::date-d));
end $function$

CREATE OR REPLACE FUNCTION public.admin_geo_delete(p_token text, p_id text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff;
begin me:=_me(p_token); if me.id is null or me.role<>'super' then return json_build_object('ok',false,'error','auth'); end if;
  if exists(select 1 from geo_units where parent_id=p_id) then return json_build_object('ok',false,'error','kids'); end if;
  if exists(select 1 from branches where p_id in (gov_id,markaz_id,local_id)) then return json_build_object('ok',false,'error','used'); end if;
  delete from geo_units where id=p_id; return json_build_object('ok',true);
end $function$

CREATE OR REPLACE FUNCTION public.admin_geo_list(p_token text, p_parent text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff;
begin me:=_me(p_token); if me.id is null or me.role<>'super' then return json_build_object('ok',false,'error','auth'); end if;
  return json_build_object('ok',true,'items',(select coalesce(json_agg(json_build_object('id',g.id,'level',g.level,'name',g.name_ar,'name_en',g.name_en,'source',g.source,'kids',(select count(*) from geo_units k where k.parent_id=g.id),'branches',(select count(*) from branches b where g.id in (b.gov_id,b.markaz_id,b.local_id))) order by g.name_ar),'[]'::json) from geo_units g where g.parent_id is not distinct from p_parent));
end $function$

CREATE OR REPLACE FUNCTION public.admin_geo_upsert(p_token text, p_id text, p_parent text, p_name text, p_name_en text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff; lv int; nid text; nm text := btrim(coalesce(p_name,''));
begin me:=_me(p_token); if me.id is null or me.role<>'super' then return json_build_object('ok',false,'error','auth'); end if;
  if length(nm)<2 or length(nm)>80 then return json_build_object('ok',false,'error','name'); end if;
  if p_id is not null and exists(select 1 from geo_units where id=p_id) then
    begin update geo_units set name_ar=nm,name_en=nullif(btrim(coalesce(p_name_en,'')),'') where id=p_id; exception when unique_violation then return json_build_object('ok',false,'error','dup'); end;
    return json_build_object('ok',true,'id',p_id);
  end if;
  if p_parent is null then lv:=1; else select level+1 into lv from geo_units where id=p_parent; if lv is null then return json_build_object('ok',false,'error','parent'); end if; end if;
  if lv>3 then return json_build_object('ok',false,'error','depth'); end if;
  nid:='X'||substr(md5(random()::text||clock_timestamp()::text),1,10);
  begin insert into geo_units(id,level,parent_id,name_ar,name_en,source,kind) values(nid,lv,p_parent,nm,nullif(btrim(coalesce(p_name_en,'')),''),'custom','custom'); exception when unique_violation then return json_build_object('ok',false,'error','dup'); end;
  return json_build_object('ok',true,'id',nid);
end $function$

CREATE OR REPLACE FUNCTION public.admin_link_auth(p_token text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare uid uuid := (select auth.uid()); st public.staff; m public.memberships; confirmed timestamptz; mail text; n int; cur uuid;
begin
  if uid is null then return json_build_object('ok',false,'error','auth'); end if;
  select u.email_confirmed_at, lower(btrim(coalesce(u.email,''))) into confirmed, mail from auth.users u where u.id = uid;
  if confirmed is null then return json_build_object('ok',false,'error','unconfirmed'); end if;
  st := public._me(p_token);
  if st.id is null then return json_build_object('ok',false,'error','token'); end if;
  -- allowlist: only the platform manager 'moamen' with this exact email; everyone else is refused until approved
  if not (st.username = 'moamen' and st.role = 'super') then return json_build_object('ok',false,'error','not_allowed'); end if;
  if mail is distinct from 'moamenmesalm@gmail.com' then return json_build_object('ok',false,'error','email_not_allowed'); end if;
  select * into m from public.memberships where staff_id = st.id and status = 'active' limit 1;
  if m.id is null then return json_build_object('ok',false,'error','no_membership'); end if;
  if m.auth_user_id is not null then
    if m.auth_user_id = uid then return json_build_object('ok',true,'linked',true,'already',true); end if;
    return json_build_object('ok',false,'error','already_linked');
  end if;
  if exists (select 1 from public.memberships x where x.auth_user_id = uid) then
    return json_build_object('ok',false,'error','uid_taken');
  end if;
  begin
    update public.memberships set auth_user_id = uid where id = m.id and auth_user_id is null;
    get diagnostics n = row_count;
  exception when unique_violation then
    return json_build_object('ok',false,'error','uid_taken');
  end;
  if n = 0 then
    -- another call linked this membership between our read and our update: report the real state, write nothing
    select x.auth_user_id into cur from public.memberships x where x.id = m.id;
    if cur = uid then return json_build_object('ok',true,'linked',true,'already',true); end if;
    if cur is null then return json_build_object('ok',false,'error','link_failed'); end if;
    return json_build_object('ok',false,'error','already_linked');
  end if;
  insert into sec.audit_log(staff_id,username,role,clinic_id,op,target_type,target_id)
    values (st.id, st.username, st.role, st.clinic_id, 'auth_link', 'staff', st.id::text);
  return json_build_object('ok',true,'linked',true,'already',false);
end $function$

CREATE OR REPLACE FUNCTION public.admin_link_requests(p_token text, p_clinic uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff; begin
 me := _me(p_token);
 if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
 if me.role<>'super' and me.clinic_id is distinct from p_clinic then return json_build_object('ok',false,'error','auth'); end if;
 if me.role='secretary' then return json_build_object('ok',false,'error','auth'); end if;
 return json_build_object('ok',true,'rows',(
  select coalesce(json_agg(json_build_object('id',lr.id,'phone',lr.phone,'email',lr.email,'created',lr.created_at,
    'name',p.name,'matched',(p.id is not null),'taken',(p.auth_user_id is not null and p.auth_user_id is distinct from lr.auth_user_id),
    'bookings',(select coalesce(json_agg(json_build_object('date',b.bdate,'time',to_char(b.btime,'HH24:MI'),'status',b.status) order by b.bdate desc, b.btime desc),'[]'::json) from (select * from bookings b2 where b2.patient_id=p.id order by b2.bdate desc, b2.btime desc limit 8) b))
   order by lr.created_at desc),'[]'::json)
  from link_requests lr left join patients p on p.id=lr.patient_id
  where lr.clinic_id=p_clinic and lr.status='pending'));
end $function$

CREATE OR REPLACE FUNCTION public.admin_login(p_user text, p_pw text, p_code text DEFAULT NULL::text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'sec', 'extensions', 'pg_temp'
AS $function$
declare st staff; tok text; m bigint; rc text; used boolean := false; c text := btrim(coalesce(p_code,''));
begin
 select * into st from staff where username=lower(btrim(coalesce(p_user,'')));
 if not found or st.pw_hash is null then perform pg_sleep(1.5); return json_build_object('ok',false,'error','auth'); end if;
 if st.locked_until is not null and st.locked_until>now() then return json_build_object('ok',false,'error','locked'); end if;
 if crypt(coalesce(p_pw,''),st.pw_hash)<>st.pw_hash then
  update staff set locked_until=case when fails+1>=5 then now()+interval '15 minutes' else null end, fails=case when fails+1>=5 then 0 else fails+1 end where id=st.id;
  insert into sec.audit_log(staff_id,username,role,clinic_id,op,target_type,target_id) values(st.id,st.username,st.role,st.clinic_id,case when st.fails+1>=5 then 'login_lockout' else 'login_failed' end,'staff',st.id::text);
  perform pg_sleep(1.5); return json_build_object('ok',false,'error','auth'); end if;
 if st.totp_on then
  if c='' then return json_build_object('ok',false,'error','2fa'); end if;
  m := sec.totp_match(st.totp_secret,c,st.totp_last);
  if m is not null then update staff set totp_last=m where id=st.id; used := true;
  else rc := encode(digest(lower(c),'sha256'),'hex');
   if rc = any(st.rec_codes) then update staff set rec_codes=array_remove(rec_codes,rc) where id=st.id; used := true;
    insert into sec.audit_log(staff_id,username,role,clinic_id,op,target_type,target_id) values(st.id,st.username,st.role,st.clinic_id,'recovery_code_used','staff',st.id::text); end if; end if;
  if not used then
   update staff set locked_until=case when fails+1>=5 then now()+interval '15 minutes' else null end, fails=case when fails+1>=5 then 0 else fails+1 end where id=st.id;
   insert into sec.audit_log(staff_id,username,role,clinic_id,op,target_type,target_id) values(st.id,st.username,st.role,st.clinic_id,'login_2fa_failed','staff',st.id::text);
   perform pg_sleep(1.5); return json_build_object('ok',false,'error','auth'); end if;
 end if;
 update staff set fails=0,locked_until=null where id=st.id; delete from sessions where expires_at<now();
 tok := encode(gen_random_bytes(32),'hex'); insert into sessions values(encode(digest(tok,'sha256'),'hex'),st.id,now()+interval '12 hours');
 insert into sec.audit_log(staff_id,username,role,clinic_id,op,target_type,target_id,after) values(st.id,st.username,st.role,st.clinic_id,'login','staff',st.id::text,jsonb_build_object('twofa',st.totp_on));
 return json_build_object('ok',true,'token',tok,'role',st.role,'name',st.name,'clinic_id',st.clinic_id,'twofa',st.totp_on);
end $function$

CREATE OR REPLACE FUNCTION public.admin_login_auth()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare uid uuid := (select auth.uid()); st public.staff; m public.memberships; confirmed timestamptz; tok text; expected text;
begin
  if uid is null then return json_build_object('ok',false,'error','auth'); end if;
  select u.email_confirmed_at into confirmed from auth.users u where u.id = uid;
  if confirmed is null then return json_build_object('ok',false,'error','unconfirmed'); end if;
  select * into m from public.memberships where auth_user_id = uid and status = 'active' and staff_id is not null limit 1;
  if m.id is null then return json_build_object('ok',false,'error','not_linked'); end if;
  select * into st from public.staff where id = m.staff_id;
  if st.id is null then return json_build_object('ok',false,'error','not_linked'); end if;
  expected := case st.role when 'doctor' then 'owner' when 'super' then 'platform_admin' when 'secretary' then 'secretary' else 'admin' end;
  if m.role is distinct from expected then return json_build_object('ok',false,'error','role_mismatch'); end if;
  if st.locked_until is not null and st.locked_until > now() then return json_build_object('ok',false,'error','locked'); end if;
  tok := encode(extensions.gen_random_bytes(32),'hex');
  insert into public.sessions values (encode(extensions.digest(tok,'sha256'),'hex'), st.id, now() + interval '12 hours');
  insert into sec.audit_log(staff_id,username,role,clinic_id,op,target_type,target_id,after)
    values (st.id, st.username, st.role, st.clinic_id, 'login_auth', 'staff', st.id::text, jsonb_build_object('via','supabase_auth'));
  return json_build_object('ok',true,'token',tok,'role',st.role,'name',st.name,'clinic_id',st.clinic_id,'twofa',coalesce(st.totp_on,false));
end $function$

CREATE OR REPLACE FUNCTION public.admin_logout(p_token text)
 RETURNS void
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
  delete from sessions where token_hash=encode(digest(coalesce(p_token,''),'sha256'),'hex');
$function$

CREATE OR REPLACE FUNCTION public.admin_move_booking(p_token text, p_id bigint, p_branch uuid, p_date date, p_time text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff; b bookings; c clinics; tm time; now_c timestamp := (now() at time zone 'Africa/Cairo'); ok boolean; begin
 me := _me(p_token);
 if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
 select * into b from bookings where id=p_id;
 if b.id is null then return json_build_object('ok',false,'error','notfound'); end if; if b.status='cancelled' then return json_build_object('ok',false,'error','cancelled'); end if;
 if me.role<>'super' and me.clinic_id is distinct from b.clinic_id then return json_build_object('ok',false,'error','auth'); end if;
 select * into c from clinics where id=b.clinic_id;
 begin tm := p_time::time; exception when others then return json_build_object('ok',false,'error','time'); end;
 if p_date is null or (p_date + tm) <= now_c or p_date > (now_c::date + 30) then return json_build_object('ok',false,'error','date'); end if;
 if not exists(select 1 from branches where id=p_branch and clinic_id=b.clinic_id) then return json_build_object('ok',false,'error','slot'); end if;
 select exists(select 1 from schedules s where s.clinic_id=b.clinic_id and s.branch_id=p_branch and s.weekday=extract(dow from p_date)::int and tm >= s.start_time and tm < s.end_time and mod((extract(epoch from (tm - s.start_time))/60)::int, c.slot_minutes)=0) into ok;
 if not ok then return json_build_object('ok',false,'error','slot'); end if;
 begin update bookings set bdate=p_date, btime=tm, branch_id=p_branch where id=p_id;
 exception when unique_violation then return json_build_object('ok',false,'error','taken'); end;
 return json_build_object('ok',true);
end $function$

CREATE OR REPLACE FUNCTION public.admin_patients(p_token text, p_clinic uuid, p_q text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff; q text; d text; begin
 me := _me(p_token);
 if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
 if me.role<>'super' and me.clinic_id is distinct from p_clinic then return json_build_object('ok',false,'error','auth'); end if;
 q := btrim(coalesce(p_q,'')); if length(q) < 2 then return json_build_object('ok',true,'rows','[]'::json); end if;
 d := regexp_replace(q,'[^0-9]','','g');
 if d like '20%' and length(d)=12 then d := substr(d,3); end if;
 if d like '0%' then d := substr(d,2); end if;
 return json_build_object('ok',true,'rows',(
  select coalesce(json_agg(json_build_object(
    'id',p.id,'name',p.name,'phone',p.phone,
    'linked',(p.auth_user_id is not null),
    'req',exists(select 1 from link_requests r where r.patient_id=p.id and r.status='pending'),
    'last',(select max(b.bdate) from bookings b where b.patient_id=p.id),
    'n',(select count(*) from bookings b where b.patient_id=p.id))
   order by (select max(b.bdate) from bookings b where b.patient_id=p.id) desc nulls last, p.name),'[]'::json)
  from (select * from patients where clinic_id=p_clinic and (name ilike '%'||q||'%' or (length(d)>=3 and phone like '%'||d||'%')) order by name limit 20) p));
end $function$

CREATE OR REPLACE FUNCTION public.admin_respond_link(p_token text, p_clinic uuid, p_id uuid, p_ok boolean)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff; lr link_requests; pat patients; begin
 me := _me(p_token);
 if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
 if me.role<>'super' and me.clinic_id is distinct from p_clinic then return json_build_object('ok',false,'error','auth'); end if;
 if me.role='secretary' then return json_build_object('ok',false,'error','auth'); end if;
 select * into lr from link_requests where id=p_id and clinic_id=p_clinic and status='pending';
 if not found then return json_build_object('ok',false,'error','gone'); end if;
 if p_ok then
  if lr.patient_id is null or lr.auth_user_id is null then return json_build_object('ok',false,'error','nomatch'); end if;
  select * into pat from patients where id=lr.patient_id and clinic_id=p_clinic;
  if not found then return json_build_object('ok',false,'error','nomatch'); end if;
  if pat.auth_user_id is not null and pat.auth_user_id<>lr.auth_user_id then return json_build_object('ok',false,'error','linked'); end if;
  update bookings set auth_user_id=lr.auth_user_id where clinic_id=p_clinic and patient_id=lr.patient_id and auth_user_id is null;
  update patients set auth_user_id=lr.auth_user_id where id=lr.patient_id;
  update link_requests set status='approved', responded_at=now() where id=p_id;
 else
  update link_requests set status='denied', responded_at=now() where id=p_id;
 end if;
 return json_build_object('ok',true);
end $function$

CREATE OR REPLACE FUNCTION public.admin_save_schedule(p_token text, p_clinic uuid, p_branch uuid, p_slot integer, p_days json)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff; x json; n int:=0;
begin
  me := _me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
  if me.role<>'super' and (me.role<>'doctor' or me.clinic_id is distinct from p_clinic) then return json_build_object('ok',false,'error','auth'); end if;
  if not exists(select 1 from branches where id=p_branch and clinic_id=p_clinic) then return json_build_object('ok',false,'error','input'); end if;
  if p_slot is null or p_slot<5 or p_slot>120 or json_typeof(p_days)<>'array' then return json_build_object('ok',false,'error','input'); end if;
  for x in select * from json_array_elements(p_days) loop
    if (x->>'d')::int not between 0 and 6 or (x->>'e')::time<=(x->>'s')::time then return json_build_object('ok',false,'error','input'); end if;
  end loop;
  delete from schedules where branch_id=p_branch;
  for x in select * from json_array_elements(p_days) loop
    insert into schedules(clinic_id,branch_id,weekday,start_time,end_time) values(p_clinic,p_branch,(x->>'d')::int,(x->>'s')::time,(x->>'e')::time); n:=n+1;
  end loop;
  update clinics set slot_minutes=p_slot where id=p_clinic;
  perform sec.log_me(me,'save_schedule','branch',p_branch::text,null,jsonb_build_object('slot',p_slot,'days',p_days)); return json_build_object('ok',true,'n',n);
exception when others then return json_build_object('ok',false,'error','input');
end $function$

CREATE OR REPLACE FUNCTION public.admin_schedule(p_token text, p_clinic uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff;
begin
  me := _me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
  if me.role<>'super' and (me.role<>'doctor' or me.clinic_id is distinct from p_clinic) then return json_build_object('ok',false,'error','auth'); end if;
  return json_build_object('ok',true,'slot',(select slot_minutes from clinics where id=p_clinic),'branches',(
    select coalesce(json_agg(json_build_object('id',b.id,'name',b.name,'days',(select coalesce(json_agg(json_build_object('d',s.weekday,'s',to_char(s.start_time,'HH24:MI'),'e',to_char(s.end_time,'HH24:MI')) order by s.weekday,s.start_time),'[]'::json) from schedules s where s.branch_id=b.id)) order by b.name),'[]'::json)
    from branches b where b.clinic_id=p_clinic));
end $function$

CREATE OR REPLACE FUNCTION public.admin_set_branch_geo(p_token text, p_branch uuid, p_gov text, p_markaz text, p_local text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff; cid uuid;
begin me:=_me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
  select clinic_id into cid from branches where id=p_branch; if cid is null then return json_build_object('ok',false,'error','branch'); end if;
  if me.role<>'super' and (me.role<>'doctor' or me.clinic_id is distinct from cid) then return json_build_object('ok',false,'error','auth'); end if;
  p_gov:=nullif(p_gov,''); p_markaz:=nullif(p_markaz,''); p_local:=nullif(p_local,'');
  if p_gov is null then p_markaz:=null; p_local:=null; end if;
  if p_gov is not null and not exists(select 1 from geo_units where id=p_gov and level=1) then return json_build_object('ok',false,'error','geo'); end if;
  if p_markaz is not null and not exists(select 1 from geo_units where id=p_markaz and level=2 and parent_id=p_gov) then return json_build_object('ok',false,'error','geo'); end if;
  if p_local is not null and not exists(select 1 from geo_units where id=p_local and level=3 and parent_id=p_markaz) then return json_build_object('ok',false,'error','geo'); end if;
  update branches set gov_id=p_gov,markaz_id=p_markaz,local_id=p_local where id=p_branch;
  return json_build_object('ok',true);
end $function$

CREATE OR REPLACE FUNCTION public.admin_set_photo(p_token text, p_clinic uuid, p_data text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff;
begin me:=_me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
  if me.role<>'super' and me.clinic_id is distinct from p_clinic then return json_build_object('ok',false,'error','auth'); end if;
  if me.role='secretary' then return json_build_object('ok',false,'error','auth'); end if;
  if p_data is null or p_data='' then update clinics set photo=null,photo_v=null where id=p_clinic; return json_build_object('ok',true); end if;
  if p_data !~ '^data:image/(jpeg|webp|png);base64,[A-Za-z0-9+/=]+$' or length(p_data)>350000 then return json_build_object('ok',false,'error','bad'); end if;
  update clinics set photo=p_data,photo_v=(extract(epoch from now())*1000)::bigint where id=p_clinic;
  if not found then return json_build_object('ok',false,'error','none'); end if;
  return json_build_object('ok',true);
end $function$

CREATE OR REPLACE FUNCTION public.admin_set_pw(p_token text, p_old text, p_new text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff;
begin
  me := _me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
  if crypt(coalesce(p_old,''),me.pw_hash)<>me.pw_hash then perform pg_sleep(1.5); return json_build_object('ok',false,'error','auth'); end if;
  if length(coalesce(p_new,''))<10 then return json_build_object('ok',false,'error','short'); end if;
  update staff set pw_hash=crypt(p_new,gen_salt('bf')) where id=me.id; perform sec.log_me(me,'change_password','staff',me.id::text,null,null);
  return json_build_object('ok',true);
end $function$

CREATE OR REPLACE FUNCTION public.admin_set_slot(p_token text, p_clinic uuid, p_slot integer)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff;
begin
  me := _me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
  if me.role<>'super' and (me.role<>'doctor' or me.clinic_id is distinct from p_clinic) then return json_build_object('ok',false,'error','auth'); end if;
  if p_slot is null or p_slot<5 or p_slot>120 then return json_build_object('ok',false,'error','input'); end if;
  update clinics set slot_minutes=p_slot where id=p_clinic;
  return json_build_object('ok',true,'slot',(select slot_minutes from clinics where id=p_clinic));
end $function$

CREATE OR REPLACE FUNCTION public.admin_stats(p_token text, p_clinic uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff; t date := (now() at time zone 'Africa/Cairo')::date; res json;
begin
  me := _me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if;
  if me.role<>'super' and (me.role<>'doctor' or me.clinic_id is distinct from p_clinic) then return json_build_object('ok',false,'error','auth'); end if;
  select json_build_object('ok',true,
    'today',(select count(*) from bookings where status<>'cancelled' and clinic_id=p_clinic and bdate=t),
    'week',(select count(*) from bookings where status<>'cancelled' and clinic_id=p_clinic and bdate between t and t+6),
    'upcoming',(select count(*) from bookings where status<>'cancelled' and clinic_id=p_clinic and bdate>=t),
    'total',(select count(*) from bookings where status<>'cancelled' and clinic_id=p_clinic),
    'patients',(select count(distinct phone) from bookings where status<>'cancelled' and clinic_id=p_clinic),
    'months',(select coalesce(json_agg(json_build_object('m',to_char(m,'YYYY-MM'),'n',(select count(*) from bookings b where b.status<>'cancelled' and b.clinic_id=p_clinic and date_trunc('month',b.bdate)=m)) order by m),'[]'::json) from generate_series(date_trunc('month',t)-interval '5 months',date_trunc('month',t),interval '1 month') m),
    'branches',(select coalesce(json_agg(json_build_object('name',br.name,'n',(select count(*) from bookings b where b.status<>'cancelled' and b.branch_id=br.id)) order by br.name),'[]'::json) from branches br where br.clinic_id=p_clinic),
    'weekdays',(select coalesce(json_agg(json_build_object('d',w,'n',(select count(*) from bookings b where b.status<>'cancelled' and b.clinic_id=p_clinic and extract(dow from b.bdate)=w)) order by w),'[]'::json) from generate_series(0,6) w)
  ) into res;
  return res;
end $function$

CREATE OR REPLACE FUNCTION public.admin_toggle_clinic(p_token text, p_clinic uuid, p_listed boolean)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff;
begin
  me := _me(p_token); if me.id is null or me.role<>'super' then return json_build_object('ok',false,'error','auth'); end if;
  update clinics set listed=p_listed where id=p_clinic; return json_build_object('ok',true);
end $function$

CREATE OR REPLACE FUNCTION public.admin_unlink(p_token text, p_clinic uuid, p_patient uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare me staff; begin me := _me(p_token); if me.id is null then return json_build_object('ok',false,'error','auth'); end if; if me.role<>'super' and me.clinic_id is distinct from p_clinic then return json_build_object('ok',false,'error','auth'); end if; if me.role='secretary' then return json_build_object('ok',false,'error','auth'); end if; update bookings set auth_user_id=null where clinic_id=p_clinic and patient_id=p_patient; update patients set auth_user_id=null where id=p_patient and clinic_id=p_clinic; update link_requests set status='revoked', responded_at=now() where clinic_id=p_clinic and patient_id=p_patient and status in ('pending','approved'); return json_build_object('ok',true); end $function$

CREATE OR REPLACE FUNCTION public.attach_booking(p_secret text, p_ref text, p_user uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare b bigint; cid uuid; ph text;
begin
 if p_secret is distinct from (select v from app_secrets where k='book_secret') then return json_build_object('ok',false,'error','auth'); end if;
 if p_user is null or p_ref is null or p_ref !~ '^MR-[0-9]{6,}$' then return json_build_object('ok',false,'error','input'); end if;
 b := nullif(ltrim(substr(p_ref,4),'0'),'')::bigint;
 if b is null then return json_build_object('ok',false,'error','input'); end if;
 update bookings set auth_user_id=p_user where id=b and auth_user_id is null;
 select clinic_id, phone into cid, ph from bookings where id=b;
 if cid is not null then
  update patients set auth_user_id=p_user where clinic_id=cid and phone=ph and (auth_user_id is null or auth_user_id=p_user);
 end if;
 return json_build_object('ok',true);
end $function$

CREATE OR REPLACE FUNCTION public.book_slot(p_clinic uuid, p_branch uuid, p_name text, p_phone text, p_reason text, p_date date, p_time text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare c clinics; tm time; now_c timestamp := (now() at time zone 'Africa/Cairo'); ok boolean; ph text; cnt int; bid bigint;
begin
  select * into c from clinics where id=p_clinic and listed;
  if not found then return json_build_object('ok',false,'error','clinic'); end if;
  p_name := btrim(coalesce(p_name,'')); ph := regexp_replace(coalesce(p_phone,''),'[^0-9+]','','g');
  if length(p_name)<2 or length(p_name)>60 then return json_build_object('ok',false,'error','name'); end if;
  if ph !~ '^(\+?20|0)?1[0-9]{9}$' then return json_build_object('ok',false,'error','phone'); end if;
  begin tm := p_time::time; exception when others then return json_build_object('ok',false,'error','time'); end;
  if p_date is null or (p_date + tm) <= now_c or p_date > (now_c::date + 30) then return json_build_object('ok',false,'error','date'); end if;
  select exists(select 1 from schedules s where s.clinic_id=p_clinic and s.branch_id=p_branch and s.weekday=extract(dow from p_date)::int
    and tm >= s.start_time and tm < s.end_time
    and mod((extract(epoch from (tm - s.start_time))/60)::int, c.slot_minutes)=0) into ok;
  if not ok then return json_build_object('ok',false,'error','slot'); end if;
  select count(*) into cnt from bookings where status<>'cancelled' and clinic_id=p_clinic and phone=ph and (bdate + btime) > now_c;
  if cnt >= 3 then return json_build_object('ok',false,'error','limit'); end if;
  select count(*) into cnt from bookings where clinic_id=p_clinic and created_at>now()-interval '10 minutes';
  if cnt >= 30 then return json_build_object('ok',false,'error','busy'); end if;
  select count(*) into cnt from bookings where phone=ph and created_at>now()-interval '1 hour';
  if cnt >= 5 then return json_build_object('ok',false,'error','busy'); end if;
  begin
    insert into bookings(clinic_id,branch_id,name,phone,reason,bdate,btime) values(p_clinic,p_branch,p_name,ph,left(nullif(btrim(coalesce(p_reason,'')),''),200),p_date,tm) returning id into bid;
  exception when unique_violation then return json_build_object('ok',false,'error','taken'); end;
  return json_build_object('ok',true,'ref','MR-'||lpad(bid::text,6,'0'));
end $function$

CREATE OR REPLACE FUNCTION public.book_slot_srv(p_secret text, p_clinic uuid, p_branch uuid, p_name text, p_phone text, p_reason text, p_date date, p_time text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
begin
  if p_secret is distinct from (select v from app_secrets where k='book_secret') then return json_build_object('ok',false,'error','auth'); end if;
  return book_slot(p_clinic,p_branch,p_name,p_phone,p_reason,p_date,p_time);
end $function$

CREATE OR REPLACE FUNCTION public.bookings_patient_link()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare pid uuid;
begin
  if new.patient_id is null then
    insert into patients(clinic_id,name,phone) values(new.clinic_id,btrim(new.name),new.phone)
      on conflict (clinic_id,phone) do nothing;
    select id into pid from patients where clinic_id=new.clinic_id and phone=new.phone;
    new.patient_id := pid;
  end if;
  return new;
end $function$

CREATE OR REPLACE FUNCTION public.cap_rows()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare n int; lim int := tg_argv[0]::int;
begin execute format('select count(*) from public.%I where user_id=$1',tg_table_name) into n using new.user_id;
if n>=lim then raise exception 'limit' using errcode='54000'; end if; return new; end $function$

CREATE OR REPLACE FUNCTION public.export_all(p_secret text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
begin
  if p_secret is distinct from (select v from app_secrets where k='book_secret') then return json_build_object('ok',false,'error','auth'); end if;
  return json_build_object('ok',true,'at',now(),
    'clinics',(select coalesce(json_agg(to_jsonb(c)),'[]'::json) from clinics c),
    'branches',(select coalesce(json_agg(to_jsonb(b)),'[]'::json) from branches b),
    'schedules',(select coalesce(json_agg(to_jsonb(s)),'[]'::json) from schedules s),
    'staff',(select coalesce(json_agg(to_jsonb(x)-'pw_hash'-'password_hash'),'[]'::json) from staff x),
    'bookings',(select coalesce(json_agg(to_jsonb(k)),'[]'::json) from bookings k));
end $function$

CREATE OR REPLACE FUNCTION public.geo_children(p_parent text)
 RETURNS json
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
  select coalesce(json_agg(json_build_object('id',g.id,'name',g.name_ar,'kind',g.kind,'lat',g.lat,'lon',g.lon) order by g.name_ar),'[]'::json)
  from geo_units g where g.parent_id is not distinct from p_parent and g.status='active' and coalesce(g.kind,'') not in ('zemam_out','police_administration');
$function$

CREATE OR REPLACE FUNCTION public.geo_search(p_q text)
 RETURNS json
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
  with q as (select norm_ar(btrim(coalesce(p_q,''))) s)
  select coalesce(json_agg(r),'[]'::json) from (
    select g.id,g.level,g.name_ar as name,
      case g.level when 1 then g.id when 2 then g.parent_id else (select p.parent_id from geo_units p where p.id=g.parent_id) end as gov_id,
      case g.level when 1 then null when 2 then g.id else g.parent_id end as markaz_id,
      case g.level when 3 then g.id else null end as local_id,
      (select string_agg(x.name_ar,' - ' order by x.level) from geo_units x where x.id in (g.id,g.parent_id,(select p.parent_id from geo_units p where p.id=g.parent_id)) and x.id<>g.id) as path
    from geo_units g,q where length(q.s)>=2 and g.search like '%'||q.s||'%' and g.status='active' and coalesce(g.kind,'') not in ('zemam_out','police_administration')
    order by (g.search like q.s||'%') desc, g.level, g.name_ar limit 12
  ) r;
$function$

CREATE OR REPLACE FUNCTION public.geo_set_search()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$ begin new.search := public.norm_ar(new.name_ar)||' '||lower(coalesce(new.name_en,'')); return new; end $function$

CREATE OR REPLACE FUNCTION public.get_photo(p_slug text)
 RETURNS text
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$ select photo from clinics where slug=p_slug and listed $function$

CREATE OR REPLACE FUNCTION public.has_perm(p_clinic uuid, p_perm text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$ select exists (
  select 1 from public.memberships m
  join public.org_branches ob on ob.org_id = m.org_id
  join public.role_permissions rp on rp.role = m.role
  where m.auth_user_id = (select auth.uid()) and m.status = 'active'
    and ob.clinic_id = p_clinic and rp.permission = p_perm) $function$

CREATE OR REPLACE FUNCTION public.list_clinics()
 RETURNS json
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
  select coalesce(json_agg(x order by x.name),'[]'::json) from (
    select c.id,c.slug,c.name,c.doctor_name,c.specialty,c.city,c.bio,c.phone,c.slot_minutes,(case when c.photo is null then null else c.photo_v end) photo_v,
      (select coalesce(json_agg(json_build_object('id',b.id,'name',b.name,'address',b.address,'city',b.city,
         'gov_id',b.gov_id,'markaz_id',b.markaz_id,'local_id',b.local_id,
         'gov_name',(select name_ar from geo_units where id=b.gov_id),'markaz_name',(select name_ar from geo_units where id=b.markaz_id),'local_name',(select name_ar from geo_units where id=b.local_id),
         'lat',(select lat from geo_units where id=coalesce(b.local_id,b.markaz_id,b.gov_id)),'lon',(select lon from geo_units where id=coalesce(b.local_id,b.markaz_id,b.gov_id))) order by b.name),'[]'::json) from branches b where b.clinic_id=c.id) branches,
      (select coalesce(json_agg(json_build_object('branch_id',s.branch_id,'weekday',s.weekday,'start',to_char(s.start_time,'HH24:MI'),'end',to_char(s.end_time,'HH24:MI')) order by s.weekday,s.start_time),'[]'::json) from schedules s where s.clinic_id=c.id) schedules
    from clinics c where c.listed
  ) x;
$function$

CREATE OR REPLACE FUNCTION public.mrdk_baby_list(p_limit integer DEFAULT 30)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare me uuid := auth.uid(); l public.family_links; cnt int; msgs jsonb; ok_baby boolean;
begin
  if me is null then raise exception 'لازم تسجل دخول الأول'; end if;
  select * into l from public.family_links f where f.owner_user_id=me and f.status='active' limit 1;
  if l.id is null then return jsonb_build_object('linked',false); end if;
  select coalesce(bool_or(allowed),false) into ok_baby from public.link_permissions where link_id=l.id and item='baby_messages';
  select count(*) into cnt from public.baby_messages m
    where m.link_id=l.id and (m.created_at at time zone 'Africa/Cairo')::date = (now() at time zone 'Africa/Cairo')::date;
  select coalesce(jsonb_agg(jsonb_build_object('body',x.body,'at',x.created_at) order by x.created_at desc),'[]'::jsonb) into msgs
    from (select * from public.baby_messages where link_id=l.id order by created_at desc
          limit greatest(1,least(coalesce(p_limit,30),100))) x;
  return jsonb_build_object('linked',true,'enabled',ok_baby,'today',cnt,'left',greatest(0,3-cnt),'messages',msgs);
end $function$

CREATE OR REPLACE FUNCTION public.mrdk_baby_send(p_body text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare me uuid := auth.uid(); l public.family_links; ok_baby boolean; cnt int; body text;
        items jsonb; sec text; pub text; priv text; preview boolean; msg text;
begin
  if me is null then raise exception 'لازم تسجل دخول الأول'; end if;
  body := btrim(coalesce(p_body,''));
  if char_length(body) < 1 or char_length(body) > 100 then raise exception 'الرسالة لازم تكون من ١ لـ١٠٠ حرف'; end if;
  select * into l from public.family_links f where f.status='active' and f.owner_user_id=me limit 1;
  if l.id is null then raise exception 'مفيش ربط شغال'; end if;
  select coalesce(bool_or(allowed),false) into ok_baby from public.link_permissions where link_id=l.id and item='baby_messages';
  if not ok_baby then raise exception 'رسايل البيبي مقفولة من عندك'; end if;
  select count(*) into cnt from public.baby_messages m where m.link_id=l.id and (m.created_at at time zone 'Africa/Cairo')::date = (now() at time zone 'Africa/Cairo')::date;
  if cnt >= 3 then raise exception 'وصلتوا حد ٣ رسايل النهاردة — نكمل بكرة'; end if;
  insert into public.baby_messages(link_id,sender_user_id,body) values (l.id,me,body);

  -- push to the linked partner (never blocks the message itself)
  begin
    preview := coalesce(l.notify_preview,true);
    msg := case when preview then 'رسالة من شريكك: '||left(body,60) else 'وصلك إشعار جديد من شريكك في مرادك.' end;
    select coalesce(jsonb_agg(jsonb_build_object('endpoint',s.endpoint,'p256dh',s.p256dh,'auth',s.auth,
             't','مرادك','b',msg,'u','/family','g','baby')),'[]'::jsonb) into items
      from public.push_subs s where s.user_id = l.partner_user_id;
    if jsonb_array_length(items) > 0 then
      select v into sec  from app_secrets where k='push_secret';
      select v into pub  from app_secrets where k='vapid_pub';
      select v into priv from app_secrets where k='vapid_priv';
      if sec is not null and pub is not null and priv is not null then
        perform net.http_post(url:='https://www.moradak.com/api/push-send',
          headers:=jsonb_build_object('content-type','application/json','x-tick',sec),
          body:=jsonb_build_object('items',items,'pub',pub,'d',priv)::jsonb);
      end if;
    end if;
  exception when others then null;
  end;

  return jsonb_build_object('ok',true,'sent',cnt+1,'left',3-(cnt+1));
end $function$

CREATE OR REPLACE FUNCTION public.mrdk_cancel_booking(p_ref text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare me uuid := auth.uid(); b public.bookings; lim timestamptz; late boolean; now_c timestamptz := now(); v_id bigint;
begin
  if me is null then raise exception 'لازم تسجل دخول الأول'; end if;
  begin v_id := nullif(regexp_replace(coalesce(p_ref,''),'[^0-9]','','g'),'')::bigint; exception when others then raise exception 'رقم الحجز مش صحيح'; end;
  if v_id is null then raise exception 'رقم الحجز مش صحيح'; end if;
  select * into b from public.bookings where id = v_id for update;
  if b.id is null or (b.auth_user_id is distinct from me and b.patient_id not in (select id from public.patients where auth_user_id = me)) then
    raise exception 'مش لاقيين الحجز ده على حسابك'; end if;
  if b.status = 'cancelled' then raise exception 'الحجز ملغي بالفعل'; end if;
  lim := ((b.bdate::text || ' ' || b.btime::text)::timestamp at time zone 'Africa/Cairo');
  late := now_c > (lim - interval '3 hours');
  update public.bookings set status='cancelled',
    cancel_reason = case when late then 'إلغاء متأخر من المريضة (أقل من 3 ساعات)' else 'إلغاء من المريضة' end,
    cancelled_by = me, cancelled_at = now_c
   where id = b.id;
  return jsonb_build_object('ok',true,'late',late);
end $function$

CREATE OR REPLACE FUNCTION public.mrdk_family_state()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare me uuid := auth.uid(); l public.family_links; r text; pname text; perms jsonb;
begin
  if me is null then raise exception 'لازم تسجل دخول الأول'; end if;
  select * into l from public.family_links f
    where f.status in ('pending','active') and (f.owner_user_id=me or f.partner_user_id=me)
    order by f.created_at desc limit 1;
  if l.id is null then return jsonb_build_object('linked',false); end if;
  r := case when l.owner_user_id=me then 'owner' else 'partner' end;
  select p.name into pname from public.patients p
    where p.auth_user_id = case when r='owner' then l.partner_user_id else l.owner_user_id end
      and p.name is not null limit 1;
  select coalesce(jsonb_object_agg(item, allowed),'{}'::jsonb) into perms
    from public.link_permissions where link_id=l.id;
  return jsonb_build_object(
    'linked',true,'link_id',l.id,'role',r,'status',l.status,
    'partner_name',coalesce(pname,''),'since',l.accepted_at,'created_at',l.created_at,
    'invite_code',case when r='owner' and l.status='pending' then l.invite_code end,
    'invite_expires_at',case when r='owner' and l.status='pending' then l.invite_expires_at end,
    'notify_preview',case when r='owner' then coalesce(l.notify_preview,false) else null end,
    'permissions',perms);
end $function$

CREATE OR REPLACE FUNCTION public.mrdk_family_view()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare me uuid := auth.uid(); l public.family_links; owner uuid;
        ok_app boolean; ok_preg boolean; ok_baby boolean;
        appt jsonb; preg jsonb; msgs jsonb; pname text; items jsonb;
begin
  if me is null then raise exception 'لازم تسجل دخول الأول'; end if;
  select * into l from public.family_links f where f.status='active' and f.partner_user_id=me limit 1;
  if l.id is null then return jsonb_build_object('linked',false); end if;
  owner := l.owner_user_id;
  select coalesce(bool_or(allowed),false) into ok_app  from public.link_permissions where link_id=l.id and item='appointments';
  select coalesce(bool_or(allowed),false) into ok_preg from public.link_permissions where link_id=l.id and item='pregnancy';
  select coalesce(bool_or(allowed),false) into ok_baby from public.link_permissions where link_id=l.id and item='baby_messages';
  select p.name into pname from public.patients p where p.auth_user_id=owner and p.name is not null limit 1;
  if ok_app then
    select to_jsonb(x) into appt from (
      select b.bdate, b.btime, c.doctor_name, c.specialty, c.name as clinic_name, br.name as branch_name
      from public.bookings b
      left join public.clinics c on c.id=b.clinic_id
      left join public.branches br on br.id=b.branch_id
      where b.bdate >= (now() at time zone 'Africa/Cairo')::date
        and coalesce(b.status,'') not in ('cancelled','cancel','denied')
        and (b.auth_user_id=owner or b.patient_id in (select id from public.patients where auth_user_id=owner))
      order by b.bdate, b.btime limit 1) x;
  end if;
  if ok_preg then
    select jsonb_build_object('week', floor(s.d/7), 'days_left', greatest(0,280-s.d), 'due', s.lp+280)
      into preg from (
        select ((now() at time zone 'Africa/Cairo')::date - h.last_period) as d, h.last_period as lp
        from public.patient_health h
        where h.user_id=owner and h.mode='pregnancy' and h.last_period is not null limit 1) s;
  end if;
  if ok_baby then
    select coalesce(jsonb_agg(jsonb_build_object('body',m.body,'at',m.created_at) order by m.created_at desc),'[]'::jsonb)
      into msgs from (select * from public.baby_messages where link_id=l.id order by created_at desc limit 20) m;
  end if;
  items := jsonb_build_object(
    'appointments', ok_app, 'pregnancy', ok_preg, 'baby_messages', ok_baby,
    'cycle', false, 'reports', false);
  return jsonb_build_object('linked',true,'partner_name',coalesce(pname,''),'since',l.accepted_at,
    'items',items,'appointment',appt,'pregnancy',preg,'messages',msgs);
end $function$

CREATE OR REPLACE FUNCTION public.mrdk_link_activate(p_link_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare me uuid := auth.uid(); n int;
begin
  if me is null then raise exception 'لازم تسجل دخول الأول'; end if;
  update public.family_links set status='active', accepted_at=now(), invite_code=null, invite_expires_at=null
    where id=p_link_id and owner_user_id=me and status='pending' and partner_user_id is not null;
  get diagnostics n = row_count;
  if n=0 then raise exception 'مفيش طلب ربط مستني موافقتك'; end if;
  insert into public.link_permissions(link_id,item,allowed)
    select p_link_id, i, false from unnest(array['appointments','pregnancy','cycle','reports','baby_messages']) i
    on conflict (link_id,item) do nothing;
  return jsonb_build_object('ok',true);
end $function$

CREATE OR REPLACE FUNCTION public.mrdk_link_invite()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare me uuid := auth.uid(); l public.family_links; code text;
begin
  if me is null then raise exception 'لازم تسجل دخول الأول'; end if;
  select * into l from public.family_links f
    where f.status in ('pending','active') and f.owner_user_id=me and f.pair_kind='spouse'
    order by f.created_at desc limit 1;
  if l.id is not null and l.status='active' then raise exception 'فيه ربط شغال بالفعل'; end if;
  if l.id is not null and l.partner_user_id is not null then
    return jsonb_build_object('ok',true,'code',l.invite_code,'expires_at',l.invite_expires_at,'awaiting_approval',true);
  end if;
  code := upper(substr(md5(random()::text||clock_timestamp()::text),1,6));
  if l.id is null then
    insert into public.family_links(owner_user_id,status,invite_code,invite_expires_at)
      values (me,'pending',code,now()+interval '24 hours') returning * into l;
  else
    update public.family_links set invite_code=code, invite_expires_at=now()+interval '24 hours'
      where id=l.id returning * into l;
  end if;
  return jsonb_build_object('ok',true,'code',l.invite_code,'expires_at',l.invite_expires_at,'awaiting_approval',false);
end $function$

CREATE OR REPLACE FUNCTION public.mrdk_link_redeem(p_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare me uuid := auth.uid(); l public.family_links;
begin
  if me is null then raise exception 'لازم تسجل دخول الأول'; end if;
  select * into l from public.family_links f
    where f.status='pending' and upper(f.invite_code)=upper(btrim(coalesce(p_code,'')))
      and f.invite_expires_at > now() and f.partner_user_id is null limit 1;
  if l.id is null then raise exception 'الكود غلط أو انتهت صلاحيته'; end if;
  if l.owner_user_id = me then raise exception 'الكود بتاعك انت'; end if;
  if exists (select 1 from public.family_links x where x.partner_user_id=me and x.status in ('pending','active')) then
    raise exception 'عندك ربط قايم بالفعل';
  end if;
  update public.family_links set partner_user_id=me where id=l.id;
  return jsonb_build_object('ok',true,'link_id',l.id);
end $function$

CREATE OR REPLACE FUNCTION public.mrdk_link_revoke()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare me uuid := auth.uid(); n int;
begin
  if me is null then raise exception 'لازم تسجل دخول الأول'; end if;
  update public.family_links set status='revoked', revoked_at=now(), revoked_by=me,
      invite_code=null, invite_expires_at=null
    where owner_user_id=me and status in ('pending','active');
  get diagnostics n = row_count;
  return jsonb_build_object('ok',true,'revoked',n);
end $function$

CREATE OR REPLACE FUNCTION public.mrdk_link_set_permission(p_item text, p_allowed boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare me uuid := auth.uid(); l public.family_links;
begin
  if me is null then raise exception 'لازم تسجل دخول الأول'; end if;
  if p_item not in ('appointments','pregnancy','cycle','reports','baby_messages') then
    raise exception 'بند غير معروف';
  end if;
  select * into l from public.family_links f
    where f.owner_user_id=me and f.status in ('pending','active') order by f.created_at desc limit 1;
  if l.id is null then raise exception 'مفيش ربط'; end if;
  insert into public.link_permissions(link_id,item,allowed,updated_at) values (l.id,p_item,coalesce(p_allowed,false),now())
    on conflict (link_id,item) do update set allowed=excluded.allowed, updated_at=now();
  return jsonb_build_object('ok',true,'item',p_item,'allowed',coalesce(p_allowed,false));
end $function$

CREATE OR REPLACE FUNCTION public.mrdk_link_set_preview(p_on boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare me uuid := auth.uid(); n int; v boolean := coalesce(p_on,false);
begin
  if me is null then raise exception 'لازم تسجل دخول الأول'; end if;
  update public.family_links set notify_preview = v
    where owner_user_id=me and status='active';
  get diagnostics n = row_count;
  if n = 0 then raise exception 'مفيش ربط شغال'; end if;
  return jsonb_build_object('ok',true,'notify_preview',v);
end $function$

CREATE OR REPLACE FUNCTION public.mrdk_move_booking(p_ref text, p_bdate date, p_btime time without time zone)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare me uuid := auth.uid(); b public.bookings; lim timestamptz; tgt timestamptz; busy int; v_id bigint;
begin
  if me is null then raise exception 'لازم تسجل دخول الأول'; end if;
  begin v_id := nullif(regexp_replace(coalesce(p_ref,''),'[^0-9]','','g'),'')::bigint; exception when others then raise exception 'رقم الحجز مش صحيح'; end;
  if v_id is null then raise exception 'رقم الحجز مش صحيح'; end if;
  select * into b from public.bookings where id = v_id for update;
  if b.id is null or (b.auth_user_id is distinct from me and b.patient_id not in (select id from public.patients where auth_user_id = me)) then
    raise exception 'مش لاقيين الحجز ده على حسابك'; end if;
  if coalesce(b.status,'') = 'cancelled' then raise exception 'الحجز ده ملغي'; end if;
  lim := ((b.bdate::text || ' ' || b.btime::text)::timestamp at time zone 'Africa/Cairo');
  if now() > lim - interval '3 hours' then raise exception 'الميعاد قرب (أقل من 3 ساعات). كلمي العيادة.'; end if;
  tgt := ((p_bdate::text || ' ' || p_btime::text)::timestamp at time zone 'Africa/Cairo');
  if tgt < now() + interval '3 hours' then raise exception 'اختاري ميعاد بعد 3 ساعات على الأقل من دلوقتي'; end if;
  select count(*) into busy from public.bookings x
   where x.clinic_id = b.clinic_id and x.branch_id = b.branch_id and x.bdate = p_bdate and x.btime = p_btime
     and x.id <> b.id and coalesce(x.status,'') <> 'cancelled';
  if busy > 0 then raise exception 'الميعاد ده محجوز، اختاري ميعاد تاني'; end if;
  begin update public.bookings set bdate = p_bdate, btime = p_btime where id = b.id; exception when unique_violation then raise exception 'الميعاد ده محجوز، اختاري ميعاد تاني'; end;
  return jsonb_build_object('ok',true,'bdate',p_bdate,'btime',p_btime);
end $function$

CREATE OR REPLACE FUNCTION public.my_bookings()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare u uuid := auth.uid(); r json;
begin
 if u is null then return json_build_object('ok',false,'error','auth'); end if;
 select coalesce(json_agg(x order by x.bdate, x.btime),'[]'::json) into r from (
  select b.clinic_id, 'MR-'||lpad(b.id::text,6,'0') as ref, b.bdate, b.btime, b.status, b.reason,
         c.name as clinic, c.doctor_name, c.specialty, c.phone as clinic_phone, c.slug,
         br.name as branch, br.address
  from bookings b join clinics c on c.id=b.clinic_id left join branches br on br.id=b.branch_id
  where b.auth_user_id=u and b.status<>'cancelled') x;
 return json_build_object('ok',true,'bookings',r);
end $function$

CREATE OR REPLACE FUNCTION public.my_link_requests()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare u uuid := auth.uid(); r json; begin
 if u is null then return json_build_object('ok',false,'error','auth'); end if;
 select coalesce(json_agg(x order by x.created_at desc),'[]'::json) into r from (
  select lr.id, lr.created_at, lr.status, c.name as clinic, c.doctor_name
  from link_requests lr join clinics c on c.id=lr.clinic_id
  where lr.auth_user_id=u and lr.status in ('pending','denied') and lr.created_at>now()-interval '30 days') x;
 return json_build_object('ok',true,'requests',r);
end $function$

CREATE OR REPLACE FUNCTION public.norm_ar(x text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$ select translate(regexp_replace(lower(coalesce(x,'')),'[\u064B-\u0652\u0640]','','g'),'أإآىة','ااايه') $function$

CREATE OR REPLACE FUNCTION public.patient_request_link(p_clinic uuid, p_phone text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare u uuid := auth.uid(); em text := lower(coalesce(auth.jwt()->>'email','')); ph text; pid uuid; n int; begin
 if u is null then return json_build_object('ok',false,'error','auth'); end if;
 if not exists(select 1 from clinics where id=p_clinic and listed) then return json_build_object('ok',false,'error','clinic'); end if;
 ph := regexp_replace(btrim(coalesce(p_phone,'')),'[^0-9+]','','g');
 if ph like '+20%' then ph := '0'||substr(ph,4); elsif ph like '0020%' then ph := '0'||substr(ph,5); elsif ph like '20%' and length(ph)=12 then ph := '0'||substr(ph,3); end if;
 if ph !~ '^01[0-9]{9}$' then return json_build_object('ok',false,'error','phone'); end if;
 if exists(select 1 from patients where clinic_id=p_clinic and auth_user_id=u) then return json_build_object('ok',false,'error','linked'); end if;
 select count(*) into n from link_requests where auth_user_id=u and status='pending';
 if n >= 5 then return json_build_object('ok',false,'error','limit'); end if;
 select count(*) into n from link_requests where auth_user_id=u and created_at>now()-interval '1 hour';
 if n >= 10 then return json_build_object('ok',false,'error','busy'); end if;
 select id into pid from patients where clinic_id=p_clinic and phone=ph;
 update link_requests set status='canceled', responded_at=now() where auth_user_id=u and clinic_id=p_clinic and status='pending';
 insert into link_requests(clinic_id,patient_id,email,phone,auth_user_id) values(p_clinic,pid,coalesce(nullif(em,''),'-'),ph,u);
 return json_build_object('ok',true);
end $function$

CREATE OR REPLACE FUNCTION public.ping()
 RETURNS integer
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$ select count(*)::int from clinics; $function$

CREATE OR REPLACE FUNCTION public.push_drop(p_secret text, p_endpoint text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
begin if p_secret is null or not exists (select 1 from app_secrets where k='push_secret' and v=p_secret) then return; end if; delete from push_subs where endpoint=p_endpoint; end $function$

CREATE OR REPLACE FUNCTION public.push_self_test()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare u uuid := auth.uid(); items jsonb; sec text; pub text; priv text; n int; lk text := 'st|'||coalesce(auth.uid()::text,'')||'|'||extract(epoch from now())::bigint;
begin if u is null then return json_build_object('ok',false,'error','auth'); end if;
select count(*) into n from push_log where push_log.k like 'st|'||u::text||'|%' and at>now()-interval '60 seconds'; if n>=3 then return json_build_object('ok',false,'error','busy'); end if;
select coalesce(jsonb_agg(jsonb_build_object('endpoint',s.endpoint,'p256dh',s.p256dh,'auth',s.auth,'t','مرادك','b','عندك إشعار جديد في تطبيق مرادك.','u','/me?t=health','g','st')),'[]'::jsonb) into items from push_subs s where s.user_id=u;
if jsonb_array_length(items)=0 then return json_build_object('ok',false,'error','nosub'); end if;
insert into push_log(k) values(lk) on conflict do nothing;
select v into sec from app_secrets where k='push_secret'; select v into pub from app_secrets where k='vapid_pub'; select v into priv from app_secrets where k='vapid_priv';
perform net.http_post(url:='https://www.moradak.com/api/push-send', headers:=jsonb_build_object('content-type','application/json','x-tick',sec), body:=jsonb_build_object('items',items,'pub',pub,'d',priv)::jsonb);
return json_build_object('ok',true); end $function$

CREATE OR REPLACE FUNCTION public.push_tick()
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
declare nowc timestamp := (now() at time zone 'Africa/Cairo'); today date := nowc::date; nowm int := extract(hour from nowc)::int*60+extract(minute from nowc)::int; items jsonb := '[]'::jsonb; r record; sec text; pub text; priv text;
begin
 delete from push_log where at < now() - interval '3 days';
 for r in
  with due as (
   select m.user_id, m.name, 'm|'||m.id||'|'||today||'|'||t as k, 'معاد الدوا بتاعك دلوقتي' as body, 'مرادك' as title, '/me?t=health' as url
   from patient_meds m, unnest(m.times) t
   where ((nowm - (split_part(t,':',1)::int*60+split_part(t,':',2)::int) + 1440) % 1440) <= 2 and not ((today||'|'||t) = any(m.taken))
   union all
   select b.auth_user_id, '', 'b1|'||b.id||'|'||b.bdate, 'موعدك بكرة الساعة '||to_char(b.btime::time,'FMHH12:MI')||' '||case when extract(hour from b.btime::time) < 12 then 'ص' else 'م' end||'، التفاصيل في التطبيق', 'مرادك', '/me'
   from bookings b where b.auth_user_id is not null and b.status not ilike '%cancel%' and b.bdate=today+1 and nowm between 1080 and 1082
   union all
   select b.auth_user_id, '', 'b2|'||b.id||'|'||b.bdate, 'موعدك بعد ساعتين', 'مرادك', '/me'
   from bookings b where b.auth_user_id is not null and b.status not ilike '%cancel%' and (b.bdate+b.btime::time) between nowc+interval '118 minutes' and nowc+interval '121 minutes')
  select d.* from due d where exists (select 1 from push_subs s where s.user_id=d.user_id)
 loop
  insert into push_log(k) values (r.k) on conflict do nothing;
  if found then
   items := items || coalesce((select jsonb_agg(jsonb_build_object('endpoint',s.endpoint,'p256dh',s.p256dh,'auth',s.auth,'t',r.title,'b',r.body,'u',r.url,'g',r.k)) from push_subs s where s.user_id=r.user_id),'[]'::jsonb);
  end if;
 end loop;
 if jsonb_array_length(items)=0 then return; end if;
 select v into sec from app_secrets where k='push_secret'; select v into pub from app_secrets where k='vapid_pub'; select v into priv from app_secrets where k='vapid_priv';
 perform net.http_post(url:='https://www.moradak.com/api/push-send', headers:=jsonb_build_object('content-type','application/json','x-tick',sec), body:=jsonb_build_object('items',items,'pub',pub,'d',priv)::jsonb);
end $function$

CREATE OR REPLACE FUNCTION public.rls_auto_enable()
 RETURNS event_trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
DECLARE
  cmd record;
  tbl name;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg_toast%' AND cmd.schema_name NOT LIKE 'pg_temp%' THEN
      BEGIN
        SELECT c.relname INTO tbl FROM pg_catalog.pg_class c WHERE c.oid = cmd.objid;
        EXECUTE format('alter table if exists %I.%I enable row level security', cmd.schema_name, tbl);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$function$

CREATE OR REPLACE FUNCTION public.taken_slots(p_clinic uuid, p_from date, p_to date)
 RETURNS TABLE(d date, t text)
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
  select bdate, to_char(btime,'HH24:MI') from bookings where clinic_id=p_clinic and bdate between p_from and least(p_to,p_from+45) and status='confirmed';
$function$

CREATE OR REPLACE FUNCTION public.unlink_clinic(p_clinic uuid)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare u uuid := auth.uid(); begin
 if u is null then return json_build_object('ok',false,'error','auth'); end if;
 update bookings set auth_user_id=null where auth_user_id=u and clinic_id=p_clinic;
 update patients set auth_user_id=null where auth_user_id=u and clinic_id=p_clinic;
 update link_requests set status='revoked', responded_at=now() where auth_user_id=u and clinic_id=p_clinic and status='approved';
 return json_build_object('ok',true);
end $function$

-- schema: sec

CREATE OR REPLACE FUNCTION sec.audit_block()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$ begin raise exception 'audit log is append-only'; end $function$

CREATE OR REPLACE FUNCTION sec.audit_trg()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'sec', 'extensions', 'pg_temp'
AS $function$
declare sid uuid; st public.staff; o jsonb; n jsonb; k text; b jsonb:='{}'::jsonb; a jsonb:='{}'::jsonb; strip text[]; jr jsonb; cid uuid; op text;
begin
 begin sid := nullif(current_setting('app.staff',true),'')::uuid; exception when others then sid:=null; end;
 if sid is null then return case when tg_op='DELETE' then old else new end; end if;
 select * into st from public.staff where id=sid;
 strip := case tg_table_name when 'bookings' then array['reason','followup_at','auth_user_id','patient_id','created_at'] when 'clinics' then array['photo'] when 'staff' then array['pw_hash','fails','locked_until','totp_secret','totp_pending','totp_on','totp_last','rec_codes'] when 'patients' then array['auth_user_id','created_at'] when 'link_requests' then array['email','phone','auth_user_id','created_at'] else array[]::text[] end;
 jr := case when tg_op='DELETE' then to_jsonb(old) else to_jsonb(new) end;
 if tg_op<>'INSERT' then o := to_jsonb(old) - strip; end if;
 if tg_op<>'DELETE' then n := to_jsonb(new) - strip; end if;
 if tg_op='UPDATE' then
  for k in select jsonb_object_keys(n) loop if n->k is distinct from o->k then b := b||jsonb_build_object(k,o->k); a := a||jsonb_build_object(k,n->k); end if; end loop;
  if a='{}'::jsonb then return new; end if;
 elsif tg_op='INSERT' then a := n; else b := o; end if;
 cid := nullif(coalesce(jr->>'clinic_id', case when tg_table_name='clinics' then jr->>'id' end),'')::uuid;
 op := lower(tg_op);
 if tg_table_name='bookings' and tg_op='UPDATE' and a->>'status'='cancelled' then op:='cancel'; end if;
 insert into sec.audit_log(staff_id,username,role,clinic_id,op,target_type,target_id,before,after) values(st.id,st.username,st.role,coalesce(cid,st.clinic_id),op,tg_table_name,jr->>'id',nullif(b,'{}'::jsonb),nullif(a,'{}'::jsonb));
 return case when tg_op='DELETE' then old else new end;
end $function$

CREATE OR REPLACE FUNCTION sec.b32dec(s text)
 RETURNS bytea
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
declare alpha text := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567'; bits text := ''; i int; c int; o bytea := '\x'; v int;
begin for i in 1..length(s) loop c := position(upper(substr(s,i,1)) in alpha); if c>0 then bits := bits || ((c-1)::bit(5))::text; end if; end loop;
 for i in 0..(length(bits)/8)-1 loop v := (substr(bits,i*8+1,8)::bit(8))::int; o := o || decode(lpad(to_hex(v),2,'0'),'hex'); end loop; return o; end $function$

CREATE OR REPLACE FUNCTION sec.b32gen()
 RETURNS text
 LANGUAGE plpgsql
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare alpha text := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567'; b bytea := gen_random_bytes(20); bits text := ''; i int; o text := '';
begin for i in 0..19 loop bits := bits || (get_byte(b,i)::bit(8))::text; end loop;
 for i in 0..31 loop o := o || substr(alpha, ((substr(bits,i*5+1,5)::bit(5))::int)+1, 1); end loop; return o; end $function$

CREATE OR REPLACE FUNCTION sec.log_me(me staff, p_op text, p_tt text, p_tid text, p_b jsonb, p_a jsonb)
 RETURNS void
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'sec', 'pg_temp'
AS $function$
 insert into sec.audit_log(staff_id,username,role,clinic_id,op,target_type,target_id,before,after) values(me.id,me.username,me.role,me.clinic_id,p_op,p_tt,p_tid,p_b,p_a) $function$

CREATE OR REPLACE FUNCTION sec.patch(fn regprocedure, a text, b text)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
declare d text := pg_get_functiondef(fn); begin if position(a in d)=0 then raise exception 'patch miss: % / %', fn, a; end if; execute replace(d,a,b); end $function$

CREATE OR REPLACE FUNCTION sec.totp(secret text, step bigint)
 RETURNS text
 LANGUAGE plpgsql
 IMMUTABLE
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare h bytea; off int; n bigint;
begin h := hmac(decode(lpad(to_hex(step),16,'0'),'hex'), sec.b32dec(secret), 'sha1'); off := get_byte(h,19) & 15;
 n := (((get_byte(h,off)&127)::bigint<<24) | (get_byte(h,off+1)::bigint<<16) | (get_byte(h,off+2)::bigint<<8) | get_byte(h,off+3)::bigint) % 1000000; return lpad(n::text,6,'0'); end $function$

CREATE OR REPLACE FUNCTION sec.totp_match(secret text, code text, last bigint)
 RETURNS bigint
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare cur bigint := floor(extract(epoch from now())/30)::bigint; s bigint; c text := regexp_replace(coalesce(code,''),'\s','','g');
begin if secret is null or c !~ '^[0-9]{6}$' then return null; end if;
 for s in cur-1..cur+1 loop if s>last and sec.totp(secret,s)=c then return s; end if; end loop; return null; end $function$
