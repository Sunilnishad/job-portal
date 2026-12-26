create table applicants(
 id uuid primary key default gen_random_uuid(),
 ref text unique not null,
 created_at timestamptz not null default now(),
 full_name text not null check(length(full_name) between 2 and 100),
 mobile text unique not null check(mobile ~ '^[6-9][0-9]{9}$'),
 alt_mobile text, email text not null check(email like '%_@_%'),
 dob date not null, gender text not null,
 state text not null, district text not null, city text not null, area text,
 pin text not null check(pin ~ '^[1-9][0-9]{5}$'),
 job_type text not null, preferred_location text, expected_salary text,
 experience text, qualification text not null,
 experience_type text not null, work_mode text not null,
 consent boolean not null check(consent)
);
create table admins(user_id uuid primary key references auth.users on delete cascade);
create table settings(id int primary key check(id=1), deadline timestamptz);
insert into settings values(1,null);

create function is_admin() returns boolean language sql stable security definer set search_path=public as
$$ select exists(select 1 from admins where user_id=auth.uid()) $$;

alter table applicants enable row level security;
alter table admins enable row level security;
alter table settings enable row level security;
create policy a_all on applicants for all to authenticated using(is_admin()) with check(is_admin());
create policy s_read on settings for select using(true);
create policy s_write on settings for update to authenticated using(is_admin()) with check(is_admin());

revoke all on applicants, admins, settings from anon, authenticated;
grant select,insert,update,delete on applicants to authenticated;
grant select on settings to anon, authenticated;
grant update on settings to authenticated;

-- The only thing the public can do: submit one application
create function submit_application(p jsonb) returns text language plpgsql security definer set search_path=public as $$
declare r applicants;
begin
 if exists(select 1 from settings where deadline < now()) then raise exception 'Applications are closed'; end if;
 r := jsonb_populate_record(null::applicants, p);
 if r.dob > current_date - interval '18 years' then raise exception 'You must be 18 or older'; end if;
 r.id := gen_random_uuid(); r.created_at := now();
 r.ref := 'JOB-'||upper(substr(replace(r.id::text,'-',''),1,10));
 insert into applicants select r.*;
 return r.ref;
exception when unique_violation then raise exception 'This mobile number is already registered';
end $$;

create function admin_stats(cats text[]) returns json language plpgsql security definer set search_path=public as $$
begin
 if not is_admin() then raise exception 'Not allowed'; end if;
 return json_build_object(
  'Total',(select count(*) from applicants),
  'Today',(select count(*) from applicants where (created_at at time zone 'Asia/Kolkata')::date=(now() at time zone 'Asia/Kolkata')::date),
  'Fresher',(select count(*) from applicants where experience_type='Fresher'),
  'Experienced',(select count(*) from applicants where experience_type='Experienced'),
  'jobs',(select coalesce(json_object_agg(c,n),'{}') from (select case when job_type=any(cats) then job_type else 'Other' end c,count(*) n from applicants group by 1) t));
end $$;
revoke execute on function admin_stats(text[]), is_admin() from public, anon;
grant execute on function admin_stats(text[]), is_admin() to authenticated;
grant execute on function submit_application(jsonb) to anon, authenticated;
