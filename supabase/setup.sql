begin;

do $koneksi_setup$
declare
  v_base_count integer;
  v_feature_count integer;
begin
  select count(*) into v_base_count from unnest(array['departments','profiles','cv_documents']) t
    where to_regclass('public.' || t) is not null;
  if v_base_count = 0 then
    execute $koneksi_base$
create table public.departments (
  code text primary key,
  name text not null unique
);

insert into public.departments (code, name)
values ('SI', 'Sistem Informasi');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  account_type text not null default 'mahasiswa'
    check (account_type in ('mahasiswa', 'alumni')),
  nrp text unique,
  department_code text references public.departments(code) on delete set null,
  entry_year smallint check (entry_year between 1950 and 2100),
  graduation_year smallint check (graduation_year between 1950 and 2100),
  phone text,
  city text,
  bio text,
  company text,
  job_title text,
  created_at timestamptz not null default now(),
  check (graduation_year is null or entry_year is null
    or graduation_year >= entry_year)
);

create index profiles_department_idx on public.profiles(department_code);

create table public.cv_documents (
  user_id uuid primary key default auth.uid()
    references public.profiles(id) on delete cascade,
  file_name text not null check (btrim(file_name) <> ''),
  storage_path text not null unique,
  file_size bigint check (file_size between 1 and 10485760),
  created_at timestamptz not null default now(),
  check (split_part(storage_path, '/', 1) = user_id::text
    and storage_path not like '%/' and position('/' in storage_path) > 0)
);

create function public.koneksi_create_profile()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name, account_type)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    case when new.raw_user_meta_data ->> 'account_type' = 'alumni'
      then 'alumni' else 'mahasiswa' end
  );
  return new;
end;
$$;

revoke all on function public.koneksi_create_profile()
from public, anon, authenticated;

create trigger koneksi_on_auth_user_created
after insert on auth.users
for each row execute function public.koneksi_create_profile();

insert into public.profiles (id, full_name, account_type)
select id, coalesce(raw_user_meta_data ->> 'full_name', ''),
  case when raw_user_meta_data ->> 'account_type' = 'alumni'
    then 'alumni' else 'mahasiswa' end
from auth.users
on conflict (id) do nothing;

alter table public.departments enable row level security;
alter table public.profiles enable row level security;
alter table public.cv_documents enable row level security;

revoke all on public.departments, public.profiles, public.cv_documents
from anon, authenticated;

grant usage on schema public to anon, authenticated;
grant select on public.departments to anon, authenticated;
grant select, insert, update on public.profiles to authenticated;
grant select, insert, update, delete on public.cv_documents to authenticated;

create policy departments_read on public.departments
for select to anon, authenticated using (true);

create policy profiles_own on public.profiles
for all to authenticated
using ((select auth.uid()) = id)
with check ((select auth.uid()) = id);

create policy cv_documents_own on public.cv_documents
for all to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('cv', 'cv', false, 10485760, array[
  'application/pdf',
  'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
])
on conflict (id) do nothing;

create policy koneksi_cv_files_own on storage.objects
for all to authenticated
using (bucket_id = 'cv'
  and (storage.foldername(name))[1] = (select auth.uid()::text))
with check (bucket_id = 'cv'
  and (storage.foldername(name))[1] = (select auth.uid()::text));
$koneksi_base$;
  elsif v_base_count <> 3 then
    raise exception 'Struktur dasar belum lengkap. Periksa departments, profiles, dan cv_documents sebelum melanjutkan.';
  end if;

  select count(*) into v_feature_count from unnest(array['profile_settings','portfolios','mentoring_requests','jobs','activities','notifications','connection_requests']) t
    where to_regclass('public.' || t) is not null;
  if v_feature_count = 0 then
    execute $koneksi_features$
do $$
begin
  if to_regclass('public.departments') is null
     or to_regclass('public.profiles') is null
     or to_regclass('public.cv_documents') is null then
    raise exception 'Database dasar belum lengkap. Jalankan koneksi_alumni_basic.sql terlebih dahulu.';
  end if;
end;
$$;

create schema if not exists koneksi_private;
revoke all on schema koneksi_private from public, anon, authenticated;
grant usage on schema koneksi_private to authenticated;

create table if not exists koneksi_private.schema_migrations (
  version text primary key,
  applied_at timestamptz not null default now()
);

do $$
begin
  if exists (select 1 from koneksi_private.schema_migrations
             where version = '20261129_01') then
    raise exception 'SQL lanjutan 20261129_01 sudah diterapkan. Tidak perlu menjalankannya kembali.';
  end if;
end;
$$;

-- Akun, privasi, pendidikan, pengalaman, dan portofolio.
alter table public.profiles
  add column if not exists avatar_path text,
  add column if not exists linkedin_url text,
  add column if not exists portfolio_url text,
  add column if not exists interests text[] not null default '{}',
  add column if not exists updated_at timestamptz not null default now();

alter table public.profiles
  add constraint koneksi_avatar_owner check (
    avatar_path is null or
    (split_part(avatar_path, '/', 1) = id::text
     and position('/' in avatar_path) > 0 and avatar_path not like '%/')),
  add constraint koneksi_linkedin_url check (
    linkedin_url is null or linkedin_url ~* '^https?://'),
  add constraint koneksi_portfolio_url check (
    portfolio_url is null or portfolio_url ~* '^https?://');

create table public.profile_settings (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  show_in_directory boolean not null default false,
  show_cv boolean not null default false,
  allow_community_messages boolean not null default true,
  notify_connections boolean not null default true,
  notify_mentoring boolean not null default true,
  notify_career boolean not null default true,
  notify_activities boolean not null default true,
  notify_email boolean not null default false,
  terms_accepted_at timestamptz,
  terms_version text,
  updated_at timestamptz not null default now()
);

create table koneksi_private.member_permissions (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  is_admin boolean not null default false,
  can_publish_activities boolean not null default false
);

create table public.education_history (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  institution text not null check (length(btrim(institution)) between 1 and 200),
  degree text,
  field_of_study text,
  start_year smallint check (start_year between 1950 and 2100),
  end_year smallint check (end_year between 1950 and 2100),
  description text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (end_year is null or start_year is null or end_year >= start_year)
);

create table public.experience_history (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  position text not null check (length(btrim(position)) between 1 and 200),
  organization text not null check (length(btrim(organization)) between 1 and 200),
  location text,
  start_date date not null,
  end_date date,
  description text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (end_date is null or end_date >= start_date)
);

create table public.skills (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(btrim(name)) between 1 and 100)
);
create unique index skills_name_unique on public.skills(lower(btrim(name)));

insert into public.skills(name) values
  ('Data Analytics'), ('UI/UX Design'), ('Software Engineering'),
  ('Business Analysis'), ('Project Management'), ('Cybersecurity');

create table public.profile_skills (
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  skill_id uuid not null references public.skills(id) on delete restrict,
  primary key (user_id, skill_id)
);

create table public.portfolios (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  title text not null check (length(btrim(title)) between 1 and 200),
  description text not null default '',
  project_role text,
  project_url text check (project_url is null or project_url ~* '^https?://'),
  started_on date,
  finished_on date,
  technologies text[] not null default '{}',
  is_published boolean not null default false,
  is_featured boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, user_id),
  check (finished_on is null or started_on is null or finished_on >= started_on)
);

create table public.portfolio_files (
  id uuid primary key default gen_random_uuid(),
  portfolio_id uuid not null,
  user_id uuid not null default auth.uid(),
  file_name text not null check (length(btrim(file_name)) between 1 and 255),
  storage_path text not null unique,
  mime_type text not null check (mime_type in ('application/pdf', 'image/jpeg', 'image/png')),
  file_size bigint not null check (file_size between 1 and 10485760),
  position smallint not null default 1 check (position > 0),
  created_at timestamptz not null default now(),
  foreign key (portfolio_id, user_id) references public.portfolios(id, user_id) on delete cascade,
  check (split_part(storage_path, '/', 1) = user_id::text
    and split_part(storage_path, '/', 2) = portfolio_id::text
    and array_length(string_to_array(storage_path, '/'), 1) = 3
    and storage_path not like '%/')
);

create table public.search_history (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  keyword text not null check (length(btrim(keyword)) between 1 and 100),
  last_used_at timestamptz not null default now(),
  unique (user_id, keyword)
);

-- Mentoring, lowongan, dan referral.
create table public.mentor_profiles (
  user_id uuid primary key default auth.uid() references public.profiles(id) on delete cascade,
  headline text not null default '',
  description text not null default '',
  topics text[] not null default '{}',
  is_available boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.mentor_slots (
  id uuid primary key default gen_random_uuid(),
  mentor_id uuid not null default auth.uid() references public.mentor_profiles(user_id) on delete cascade,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  meeting_mode text not null default 'online' check (meeting_mode in ('online', 'offline')),
  is_open boolean not null default true,
  created_at timestamptz not null default now(),
  unique (id, mentor_id),
  check (ends_at > starts_at)
);

create table public.mentoring_requests (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id) on delete cascade,
  mentor_id uuid not null references public.mentor_profiles(user_id) on delete cascade,
  slot_id uuid,
  goals text not null check (length(btrim(goals)) between 1 and 3000),
  preparation text not null default '',
  availability_notes text not null default '',
  proposed_start timestamptz,
  proposed_end timestamptz,
  confirmed_start timestamptz,
  confirmed_end timestamptz,
  meeting_url text check (meeting_url is null or meeting_url ~* '^https?://'),
  meeting_notes text,
  status text not null default 'pending'
    check (status in ('pending', 'accepted', 'rejected', 'cancelled', 'completed')),
  response_note text,
  responded_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (slot_id, mentor_id) references public.mentor_slots(id, mentor_id),
  check (student_id <> mentor_id),
  check ((proposed_start is null and proposed_end is null)
    or (proposed_start is not null and proposed_end is not null and proposed_end > proposed_start)),
  check ((confirmed_start is null and confirmed_end is null)
    or (confirmed_start is not null and confirmed_end is not null and confirmed_end > confirmed_start)),
  check (status not in ('accepted', 'completed')
    or (confirmed_start is not null and confirmed_end is not null))
);
create unique index mentoring_one_pending on public.mentoring_requests(student_id, mentor_id)
  where status = 'pending';
create unique index mentoring_one_accepted_slot on public.mentoring_requests(slot_id)
  where status = 'accepted' and slot_id is not null;

create table public.jobs (
  id uuid primary key default gen_random_uuid(),
  posted_by uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  title text not null check (length(btrim(title)) between 1 and 200),
  company text not null check (length(btrim(company)) between 1 and 200),
  location text not null default '',
  employment_type text not null check (
    employment_type in ('full_time', 'part_time', 'contract', 'internship', 'freelance')),
  workplace text not null default 'onsite' check (workplace in ('onsite', 'hybrid', 'remote')),
  description text not null check (length(btrim(description)) > 0),
  responsibilities text[] not null default '{}',
  qualifications text[] not null default '{}',
  benefits text[] not null default '{}',
  application_url text check (application_url is null or application_url ~* '^https?://'),
  closes_at timestamptz,
  allows_referral boolean not null default true,
  is_highlighted boolean not null default false,
  status text not null default 'draft' check (status in ('draft', 'published', 'closed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.referral_requests (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null references public.jobs(id) on delete restrict,
  student_id uuid not null references public.profiles(id) on delete cascade,
  alumni_id uuid not null references public.profiles(id) on delete cascade,
  motivation text not null check (length(btrim(motivation)) between 1 and 3000),
  cv_file_name text,
  cv_storage_path text,
  status text not null default 'pending'
    check (status in ('pending', 'in_review', 'approved', 'rejected', 'cancelled')),
  response_note text,
  responded_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (student_id <> alumni_id),
  check (cv_storage_path is null or split_part(cv_storage_path, '/', 1) = student_id::text)
);
create unique index referral_one_active on public.referral_requests(student_id, job_id)
  where status in ('pending', 'in_review', 'approved');

-- Kegiatan IKASI dan dokumentasi.
create table public.activities (
  id uuid primary key default gen_random_uuid(),
  created_by uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  title text not null check (length(btrim(title)) between 1 and 200),
  category text not null check (category in ('seminar', 'workshop', 'career')),
  starts_at timestamptz not null,
  ends_at timestamptz,
  location text not null check (length(btrim(location)) between 1 and 300),
  description text not null default '',
  status text not null default 'draft' check (status in ('draft', 'published', 'cancelled')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (ends_at is null or ends_at > starts_at)
);

create table public.activity_photos (
  id uuid primary key default gen_random_uuid(),
  activity_id uuid not null references public.activities(id) on delete cascade,
  uploaded_by uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  storage_path text not null unique,
  caption text,
  position smallint not null check (position between 1 and 5),
  mime_type text not null check (mime_type in ('image/jpeg', 'image/png')),
  file_size bigint not null check (file_size between 1 and 5242880),
  created_at timestamptz not null default now(),
  unique (activity_id, position),
  check (split_part(storage_path, '/', 1) = uploaded_by::text
    and split_part(storage_path, '/', 2) = activity_id::text
    and array_length(string_to_array(storage_path, '/'), 1) = 3
    and storage_path not like '%/')
);

create table public.activity_links (
  id uuid primary key default gen_random_uuid(),
  activity_id uuid not null references public.activities(id) on delete cascade,
  title text not null check (length(btrim(title)) between 1 and 200),
  url text not null check (url ~* '^https?://'),
  position smallint not null default 1 check (position > 0)
);

-- Koneksi anggota, percakapan, dan notifikasi.
create table public.connection_requests (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references public.profiles(id) on delete cascade,
  recipient_id uuid not null references public.profiles(id) on delete cascade,
  status text not null default 'pending'
    check (status in ('pending', 'accepted', 'rejected', 'cancelled')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (sender_id <> recipient_id)
);
create unique index connection_one_active_pair on public.connection_requests
  (least(sender_id, recipient_id), greatest(sender_id, recipient_id))
  where status in ('pending', 'accepted');

create table public.conversations (
  id uuid primary key default gen_random_uuid(),
  member_one uuid not null references public.profiles(id) on delete cascade,
  member_two uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (member_one, member_two),
  check (member_one < member_two)
);

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  sender_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (length(btrim(body)) between 1 and 5000),
  created_at timestamptz not null default now(),
  read_at timestamptz
);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  actor_id uuid references public.profiles(id) on delete set null,
  category text not null check (
    category in ('security', 'connections', 'messages', 'mentoring', 'career', 'activities')),
  event_type text not null,
  title text not null,
  body text not null default '',
  resource_type text check (
    resource_type in ('connection', 'conversation', 'mentoring', 'referral', 'job', 'activity', 'profile')),
  resource_id uuid,
  read_at timestamptz,
  created_at timestamptz not null default now(),
  check ((resource_type is null) = (resource_id is null))
);

-- Indeks untuk daftar, filter, dan relasi.
create index education_user_idx on public.education_history(user_id);
create index experience_user_idx on public.experience_history(user_id);
create index profile_skills_skill_idx on public.profile_skills(skill_id);
create index portfolios_user_idx on public.portfolios(user_id, created_at desc);
create index portfolio_files_portfolio_idx on public.portfolio_files(portfolio_id);
create index search_history_user_idx on public.search_history(user_id, last_used_at desc);
create index profiles_directory_filters_idx on public.profiles(account_type, entry_year);
create index mentor_slots_mentor_time_idx on public.mentor_slots(mentor_id, starts_at);
create index mentoring_student_idx on public.mentoring_requests(student_id, created_at desc);
create index mentoring_mentor_idx on public.mentoring_requests(mentor_id, created_at desc);
create index jobs_poster_idx on public.jobs(posted_by);
create index jobs_list_idx on public.jobs(status, employment_type, created_at desc);
create index referral_job_idx on public.referral_requests(job_id);
create index referral_student_idx on public.referral_requests(student_id, created_at desc);
create index referral_alumni_idx on public.referral_requests(alumni_id, created_at desc);
create index activities_author_idx on public.activities(created_by);
create index activities_list_idx on public.activities(status, category, starts_at);
create index activity_photos_uploader_idx on public.activity_photos(uploaded_by);
create index activity_links_activity_idx on public.activity_links(activity_id);
create index connections_sender_idx on public.connection_requests(sender_id, status);
create index connections_recipient_idx on public.connection_requests(recipient_id, status);
create index conversations_member_two_idx on public.conversations(member_two);
create index messages_conversation_idx on public.messages(conversation_id, created_at desc);
create index messages_sender_idx on public.messages(sender_id);
create index notifications_user_idx on public.notifications(user_id, created_at desc);
create index notifications_actor_idx on public.notifications(actor_id);
create index notifications_unread_idx on public.notifications(user_id) where read_at is null;

-- Pemeriksaan akses. Fungsi internal tidak menjadi API publik.
create function koneksi_private.has_role(p_role text)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.profiles
    where id = (select auth.uid()) and account_type = p_role);
$$;

create function koneksi_private.is_admin()
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from koneksi_private.member_permissions
    where user_id = (select auth.uid()) and is_admin);
$$;

create function koneksi_private.is_activity_contributor()
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from koneksi_private.member_permissions
    where user_id = (select auth.uid()) and (is_admin or can_publish_activities));
$$;

create function koneksi_private.can_view_member(p_user uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select (select auth.uid()) is not null and exists (
    select 1 from public.profiles p join public.profile_settings s on s.user_id = p.id
    where p.id = p_user and (p.id = (select auth.uid()) or s.show_in_directory));
$$;

create function koneksi_private.can_manage_activity(p_activity uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.activities a where a.id = p_activity
    and ((a.created_by = (select auth.uid()) and koneksi_private.is_activity_contributor())
      or koneksi_private.is_admin()));
$$;

create function koneksi_private.can_view_portfolio(p_portfolio uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.portfolios p where p.id = p_portfolio
    and (p.user_id = (select auth.uid())
      or (p.is_published and koneksi_private.can_view_member(p.user_id))));
$$;

create function koneksi_private.is_connected(p_other uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.connection_requests c where c.status = 'accepted'
    and ((c.sender_id = (select auth.uid()) and c.recipient_id = p_other)
      or (c.recipient_id = (select auth.uid()) and c.sender_id = p_other)));
$$;

create function koneksi_private.is_conversation_member(p_conversation uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.conversations c where c.id = p_conversation
    and (select auth.uid()) in (c.member_one, c.member_two));
$$;

create function koneksi_private.slot_is_available(p_slot uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select (select auth.uid()) is not null and exists (
    select 1 from public.mentor_slots s where s.id = p_slot and s.is_open and s.starts_at > now()
      and not exists (select 1 from public.mentoring_requests r
        where r.status = 'accepted'
          and (r.mentor_id = s.mentor_id or r.student_id = (select auth.uid()))
          and r.confirmed_start < s.ends_at and r.confirmed_end > s.starts_at));
$$;

create function koneksi_private.guard_booked_slot()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if (new.starts_at, new.ends_at, new.meeting_mode) is distinct from
    (old.starts_at, old.ends_at, old.meeting_mode)
    and exists (select 1 from public.mentoring_requests where slot_id = old.id and status = 'accepted') then
    raise exception 'Slot yang telah dipesan tidak dapat diubah waktunya.';
  end if;
  return new;
end;
$$;
create trigger koneksi_guard_slot before update on public.mentor_slots
for each row execute function koneksi_private.guard_booked_slot();

create function koneksi_private.can_view_cv(p_user uuid, p_path text)
returns boolean language sql stable security definer set search_path = '' as $$
  select (select auth.uid()) is not null and (
    p_user = (select auth.uid())
    or exists (select 1 from public.profile_settings s
      where s.user_id = p_user and s.show_cv
        and koneksi_private.can_view_member(p_user)
        and exists (select 1 from public.cv_documents c
                    where c.user_id = p_user and c.storage_path = p_path))
    or exists (select 1 from public.referral_requests r
      where r.student_id = p_user and r.alumni_id = (select auth.uid())
        and r.cv_storage_path = p_path and r.status in ('pending', 'in_review', 'approved')));
$$;

create function koneksi_private.can_read_asset(p_bucket text, p_path text)
returns boolean language plpgsql stable security definer set search_path = '' as $$
declare v_user uuid := auth.uid();
begin
  if v_user is null then return false; end if;
  if split_part(p_path, '/', 1) = v_user::text then return true; end if;
  case p_bucket
    when 'cv' then
      return koneksi_private.can_view_cv(split_part(p_path, '/', 1)::uuid, p_path);
    when 'avatars' then
      return exists (select 1 from public.profiles p where p.avatar_path = p_path
        and (koneksi_private.can_view_member(p.id) or koneksi_private.is_connected(p.id)
          or exists (select 1 from public.conversations c
            where p.id in (c.member_one, c.member_two) and v_user in (c.member_one, c.member_two))));
    when 'portfolios' then
      return exists (select 1 from public.portfolio_files f where f.storage_path = p_path
        and koneksi_private.can_view_portfolio(f.portfolio_id));
    when 'activity-photos' then
      return exists (select 1 from public.activity_photos f
        join public.activities a on a.id = f.activity_id where f.storage_path = p_path
          and (a.status = 'published' or koneksi_private.can_manage_activity(a.id)));
    else return false;
  end case;
exception when invalid_text_representation then return false;
end;
$$;

create function koneksi_private.can_write_asset(p_bucket text, p_path text)
returns boolean language plpgsql stable security definer set search_path = '' as $$
declare v_user uuid := auth.uid(); v_parts text[] := string_to_array(p_path, '/');
begin
  if v_user is null or v_parts[1] <> v_user::text or p_path like '%/' then
    return false;
  end if;
  case p_bucket
    when 'avatars' then return array_length(v_parts, 1) = 2;
    when 'portfolios' then
      return array_length(v_parts, 1) = 3 and exists (
        select 1 from public.portfolios where id = v_parts[2]::uuid and user_id = v_user);
    when 'activity-photos' then
      return array_length(v_parts, 1) = 3
        and koneksi_private.can_manage_activity(v_parts[2]::uuid);
    else return false;
  end case;
exception when invalid_text_representation then return false;
end;
$$;

create function koneksi_private.touch_updated_at()
returns trigger language plpgsql set search_path = '' as $$
begin new.updated_at := now(); return new; end;
$$;

do $$
declare v_table text;
begin
  foreach v_table in array array[
    'profiles', 'profile_settings', 'education_history', 'experience_history',
    'portfolios', 'mentor_profiles', 'mentoring_requests', 'jobs',
    'referral_requests', 'activities', 'connection_requests'] loop
    execute format('create trigger koneksi_touch_updated_at before update on public.%I
      for each row execute function koneksi_private.touch_updated_at()', v_table);
  end loop;
end;
$$;

create function koneksi_private.emit_notification(
  p_user uuid, p_actor uuid, p_category text, p_event text,
  p_title text, p_body text, p_resource_type text, p_resource_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare v_settings public.profile_settings%rowtype; v_enabled boolean;
begin
  if p_user is null or p_user = p_actor then return; end if;
  select * into v_settings from public.profile_settings where user_id = p_user;
  if not found then return; end if;
  v_enabled := case p_category
    when 'security' then true
    when 'connections' then v_settings.notify_connections
    when 'messages' then v_settings.notify_connections
    when 'mentoring' then v_settings.notify_mentoring
    when 'career' then v_settings.notify_career
    when 'activities' then v_settings.notify_activities
    else false end;
  if v_enabled then
    insert into public.notifications(user_id, actor_id, category, event_type,
      title, body, resource_type, resource_id)
    values (p_user, p_actor, p_category, p_event, p_title,
      coalesce(p_body, ''), p_resource_type, p_resource_id);
  end if;
end;
$$;

create function koneksi_private.after_profile_created()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profile_settings(user_id) values (new.id) on conflict do nothing;
  return new;
end;
$$;
create trigger koneksi_profile_defaults after insert on public.profiles
for each row execute function koneksi_private.after_profile_created();

insert into public.profile_settings(user_id)
select id from public.profiles on conflict do nothing;

create function koneksi_private.parse_year(p_value text)
returns smallint language sql immutable set search_path = '' as $$
  select case when p_value ~ '^[0-9]{4}$' then
    case when p_value::integer between 1950 and 2100 then p_value::smallint end end;
$$;

create or replace function public.koneksi_create_profile()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_department text;
begin
  select code into v_department from public.departments
  where code = new.raw_user_meta_data ->> 'department_code';
  if v_department is null then
    select code into v_department from public.departments where code = 'SI';
  end if;
  insert into public.profiles(id, full_name, account_type, nrp, department_code,
    entry_year, graduation_year)
  values (new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name', ''),
    case when new.raw_user_meta_data ->> 'account_type' = 'alumni'
      then 'alumni' else 'mahasiswa' end,
    nullif(btrim(new.raw_user_meta_data ->> 'nrp'), ''), v_department,
    koneksi_private.parse_year(new.raw_user_meta_data ->> 'entry_year'),
    koneksi_private.parse_year(new.raw_user_meta_data ->> 'graduation_year'));
  if new.raw_user_meta_data ->> 'accepted_terms' = 'true' then
    update public.profile_settings set terms_accepted_at = now(),
      terms_version = coalesce(new.raw_user_meta_data ->> 'terms_version', '2026-11')
    where user_id = new.id;
  end if;
  return new;
end;
$$;
revoke all on function public.koneksi_create_profile() from public, anon, authenticated;

-- API pengajuan mentoring. Perubahan status dilakukan secara atomik.
create function public.request_mentoring(
  p_mentor_id uuid, p_goals text,
  p_preparation text default '', p_availability_notes text default '',
  p_slot_id uuid default null,
  p_proposed_start timestamptz default null, p_proposed_end timestamptz default null)
returns uuid language plpgsql security definer set search_path = '' as $$
declare v_user uuid := auth.uid(); v_id uuid; v_slot public.mentor_slots%rowtype;
begin
  if not koneksi_private.has_role('mahasiswa') then
    raise exception using errcode = '42501', message = 'Pengajuan mentoring hanya untuk mahasiswa.';
  end if;
  if not exists (select 1 from public.mentor_profiles m join public.profiles p on p.id = m.user_id
    where m.user_id = p_mentor_id and m.is_available and p.account_type = 'alumni'
      and koneksi_private.can_view_member(p.id)) then
    raise exception 'Mentor tidak tersedia atau tidak tampil di direktori.';
  end if;
  if p_slot_id is not null then
    select * into v_slot from public.mentor_slots where id = p_slot_id
      and mentor_id = p_mentor_id and is_open and starts_at > now() for update;
    if not found or exists (select 1 from public.mentoring_requests
      where slot_id = p_slot_id and status = 'accepted') then
      raise exception 'Slot mentor tidak tersedia.';
    end if;
    p_proposed_start := v_slot.starts_at;
    p_proposed_end := v_slot.ends_at;
  end if;
  if (p_proposed_start is null) <> (p_proposed_end is null)
    or (p_proposed_start is not null and
      (p_proposed_start <= now() or p_proposed_end <= p_proposed_start)) then
    raise exception 'Waktu usulan harus lengkap, berurutan, dan berada di masa depan.';
  end if;
  insert into public.mentoring_requests(student_id, mentor_id, goals, preparation,
    availability_notes, slot_id, proposed_start, proposed_end)
  values (v_user, p_mentor_id, p_goals, coalesce(p_preparation, ''),
    coalesce(p_availability_notes, ''), p_slot_id, p_proposed_start, p_proposed_end)
  returning id into v_id;
  perform koneksi_private.emit_notification(p_mentor_id, v_user, 'mentoring', 'mentoring_requested',
    'Pengajuan mentoring baru', p_goals, 'mentoring', v_id);
  return v_id;
end;
$$;

create function public.respond_mentoring(
  p_request_id uuid, p_action text, p_note text default null,
  p_start timestamptz default null, p_end timestamptz default null,
  p_meeting_url text default null)
returns void language plpgsql security definer set search_path = '' as $$
declare v_user uuid := auth.uid(); v_request public.mentoring_requests%rowtype;
  v_start timestamptz; v_end timestamptz; v_target uuid; v_status text;
  v_slot public.mentor_slots%rowtype;
begin
  if v_user is null then raise exception using errcode = '42501', message = 'Silakan login.'; end if;
  select * into v_request from public.mentoring_requests where id = p_request_id for update;
  if not found or v_user not in (v_request.student_id, v_request.mentor_id) then
    raise exception using errcode = '42501', message = 'Pengajuan tidak dapat diakses.';
  end if;
  if p_action in ('accept', 'reject') then
    if v_user <> v_request.mentor_id or v_request.status <> 'pending' then
      raise exception using errcode = '42501', message = 'Hanya mentor dapat merespons pengajuan pending.';
    end if;
    if p_action = 'accept' then
      v_start := coalesce(p_start, v_request.proposed_start);
      v_end := coalesce(p_end, v_request.proposed_end);
      if v_start is null or v_end is null or v_start <= now() or v_end <= v_start then
        raise exception 'Isi waktu konfirmasi yang valid di masa depan.';
      end if;
      perform 1 from public.profiles where id in (v_request.mentor_id, v_request.student_id)
        order by id for update;
      if exists (select 1 from public.mentoring_requests r where r.status = 'accepted'
        and r.id <> p_request_id and (r.mentor_id in (v_request.mentor_id, v_request.student_id)
          or r.student_id in (v_request.mentor_id, v_request.student_id))
        and r.confirmed_start < v_end and r.confirmed_end > v_start) then
        raise exception 'Jadwal bertabrakan dengan sesi mentoring yang telah diterima.';
      end if;
      if v_request.slot_id is not null then
        select * into v_slot from public.mentor_slots where id = v_request.slot_id and is_open for update;
        if not found or exists (select 1 from public.mentoring_requests
          where slot_id = v_request.slot_id and status = 'accepted' and id <> p_request_id) then
          raise exception 'Slot sudah tidak tersedia.';
        end if;
        if v_start <> v_slot.starts_at or v_end <> v_slot.ends_at then
          raise exception 'Waktu slot telah berubah atau tidak cocok. Ajukan kembali dengan slot terbaru.';
        end if;
      end if;
      v_status := 'accepted';
      update public.mentoring_requests set confirmed_start = v_start, confirmed_end = v_end,
        meeting_url = p_meeting_url where id = p_request_id;
    else v_status := 'rejected'; end if;
  elsif p_action = 'cancel' then
    if v_request.status not in ('pending', 'accepted') then raise exception 'Sesi tidak dapat dibatalkan.'; end if;
    v_status := 'cancelled';
  elsif p_action = 'complete' then
    if v_user <> v_request.mentor_id or v_request.status <> 'accepted'
      or v_request.confirmed_end > now() then
      raise exception using errcode = '42501', message = 'Mentor dapat menyelesaikan sesi setelah waktunya berakhir.';
    end if;
    v_status := 'completed';
  elsif p_action = 'set_meeting' then
    if v_user <> v_request.mentor_id or v_request.status <> 'accepted' then
      raise exception using errcode = '42501', message = 'Tautan pertemuan hanya dapat diubah mentor pada sesi diterima.';
    end if;
    update public.mentoring_requests set meeting_url = p_meeting_url,
      meeting_notes = p_note where id = p_request_id;
    perform koneksi_private.emit_notification(v_request.student_id, v_user, 'mentoring',
      'mentoring_meeting_updated', 'Informasi pertemuan diperbarui', p_note, 'mentoring', p_request_id);
    return;
  else raise exception 'Tindakan mentoring tidak dikenal.'; end if;
  update public.mentoring_requests set status = v_status, response_note = p_note,
    responded_at = now() where id = p_request_id;
  v_target := case when v_user = v_request.student_id then v_request.mentor_id else v_request.student_id end;
  perform koneksi_private.emit_notification(v_target, v_user, 'mentoring',
    'mentoring_' || v_status, 'Status mentoring: ' || v_status, p_note, 'mentoring', p_request_id);
end;
$$;

-- API referral menyimpan salinan path CV saat pengajuan, bukan CV milik orang lain.
create function public.request_referral(p_job_id uuid, p_motivation text)
returns uuid language plpgsql security definer set search_path = '' as $$
declare v_user uuid := auth.uid(); v_id uuid; v_job public.jobs%rowtype; v_cv public.cv_documents%rowtype;
begin
  if not koneksi_private.has_role('mahasiswa') then
    raise exception using errcode = '42501', message = 'Pengajuan referral hanya untuk mahasiswa.';
  end if;
  select * into v_job from public.jobs where id = p_job_id for share;
  if not found or v_job.status <> 'published' or not v_job.allows_referral
    or (v_job.closes_at is not null and v_job.closes_at <= now()) then
    raise exception 'Lowongan tidak menerima pengajuan referral.';
  end if;
  if not exists (select 1 from public.profiles where id = v_job.posted_by and account_type = 'alumni') then
    raise exception 'Pemberi referral harus alumni.';
  end if;
  select * into v_cv from public.cv_documents where user_id = v_user;
  insert into public.referral_requests(job_id, student_id, alumni_id, motivation, cv_file_name, cv_storage_path)
  values (p_job_id, v_user, v_job.posted_by, p_motivation, v_cv.file_name, v_cv.storage_path)
  returning id into v_id;
  perform koneksi_private.emit_notification(v_job.posted_by, v_user, 'career', 'referral_requested',
    'Pengajuan referral baru', v_job.title, 'referral', v_id);
  return v_id;
end;
$$;

create function public.respond_referral(p_request_id uuid, p_status text, p_note text default null)
returns void language plpgsql security definer set search_path = '' as $$
declare v_user uuid := auth.uid(); v_request public.referral_requests%rowtype; v_target uuid;
begin
  if v_user is null then raise exception using errcode = '42501', message = 'Silakan login.'; end if;
  select * into v_request from public.referral_requests where id = p_request_id for update;
  if not found or v_user not in (v_request.student_id, v_request.alumni_id) then
    raise exception using errcode = '42501', message = 'Pengajuan tidak dapat diakses.';
  end if;
  if v_request.status not in ('pending', 'in_review') then raise exception 'Pengajuan sudah selesai.'; end if;
  if p_status = 'cancelled' then
    if v_user <> v_request.student_id then
      raise exception using errcode = '42501', message = 'Hanya pemohon dapat membatalkan referral.';
    end if;
  elsif p_status in ('in_review', 'approved', 'rejected') then
    if v_user <> v_request.alumni_id then
      raise exception using errcode = '42501', message = 'Hanya alumni tujuan dapat memproses referral.';
    end if;
    if p_status = v_request.status then raise exception 'Status tersebut sudah aktif.'; end if;
  else raise exception 'Status referral tidak dikenal.'; end if;
  update public.referral_requests set status = p_status, response_note = p_note,
    responded_at = now() where id = p_request_id;
  v_target := case when v_user = v_request.student_id then v_request.alumni_id else v_request.student_id end;
  perform koneksi_private.emit_notification(v_target, v_user, 'career', 'referral_' || p_status,
    'Status referral: ' || p_status, p_note, 'referral', p_request_id);
end;
$$;

-- API koneksi dan pesan pribadi.
create function public.request_connection(p_recipient_id uuid)
returns uuid language plpgsql security definer set search_path = '' as $$
declare v_user uuid := auth.uid(); v_id uuid;
begin
  if v_user is null or v_user = p_recipient_id
    or not koneksi_private.can_view_member(p_recipient_id) then
    raise exception using errcode = '42501', message = 'Anggota tujuan tidak dapat dihubungi.';
  end if;
  insert into public.connection_requests(sender_id, recipient_id)
  values (v_user, p_recipient_id) returning id into v_id;
  perform koneksi_private.emit_notification(p_recipient_id, v_user, 'connections',
    'connection_requested', 'Permintaan koneksi baru', '', 'connection', v_id);
  return v_id;
end;
$$;

create function public.respond_connection(p_request_id uuid, p_action text)
returns void language plpgsql security definer set search_path = '' as $$
declare v_user uuid := auth.uid(); v_request public.connection_requests%rowtype;
  v_status text; v_target uuid;
begin
  if v_user is null then raise exception using errcode = '42501', message = 'Silakan login.'; end if;
  select * into v_request from public.connection_requests where id = p_request_id for update;
  if not found or v_user not in (v_request.sender_id, v_request.recipient_id) then
    raise exception using errcode = '42501', message = 'Permintaan tidak dapat diakses.';
  end if;
  if p_action in ('accept', 'reject') then
    if v_user <> v_request.recipient_id or v_request.status <> 'pending' then
      raise exception using errcode = '42501', message = 'Hanya penerima dapat merespons permintaan pending.';
    end if;
    v_status := case p_action when 'accept' then 'accepted' else 'rejected' end;
  elsif p_action = 'cancel' then
    if v_request.status not in ('pending', 'accepted')
      or (v_request.status = 'pending' and v_user <> v_request.sender_id) then
      raise exception using errcode = '42501', message = 'Permintaan tidak dapat dibatalkan oleh akun ini.';
    end if;
    v_status := 'cancelled';
  else raise exception 'Tindakan koneksi tidak dikenal.'; end if;
  update public.connection_requests set status = v_status where id = p_request_id;
  v_target := case when v_user = v_request.sender_id then v_request.recipient_id else v_request.sender_id end;
  perform koneksi_private.emit_notification(v_target, v_user, 'connections', 'connection_' || v_status,
    'Status koneksi: ' || v_status, '', 'connection', p_request_id);
end;
$$;

create function public.send_message(p_recipient_id uuid, p_body text)
returns uuid language plpgsql security definer set search_path = '' as $$
declare v_user uuid := auth.uid(); v_conversation uuid; v_message uuid;
begin
  if v_user is null or v_user = p_recipient_id then
    raise exception using errcode = '42501', message = 'Penerima pesan tidak valid.';
  end if;
  if not exists (select 1 from public.profile_settings where user_id = p_recipient_id
    and allow_community_messages) then
    raise exception using errcode = '42501', message = 'Penerima menonaktifkan pesan komunitas.';
  end if;
  if not (koneksi_private.can_view_member(p_recipient_id)
    or koneksi_private.is_connected(p_recipient_id)
    or exists (select 1 from public.conversations c
      where c.member_one = least(v_user, p_recipient_id)
        and c.member_two = greatest(v_user, p_recipient_id))) then
    raise exception using errcode = '42501', message = 'Penerima tidak dapat dihubungi.';
  end if;
  insert into public.conversations(member_one, member_two)
  values (least(v_user, p_recipient_id), greatest(v_user, p_recipient_id))
  on conflict (member_one, member_two) do update set member_one = excluded.member_one
  returning id into v_conversation;
  insert into public.messages(conversation_id, sender_id, body)
  values (v_conversation, v_user, p_body) returning id into v_message;
  perform koneksi_private.emit_notification(p_recipient_id, v_user, 'messages', 'message_received',
    'Pesan baru', left(p_body, 150), 'conversation', v_conversation);
  return v_message;
end;
$$;

create function public.mark_conversation_read(p_conversation_id uuid)
returns integer language plpgsql security definer set search_path = '' as $$
declare v_count integer;
begin
  if not koneksi_private.is_conversation_member(p_conversation_id) then
    raise exception using errcode = '42501', message = 'Percakapan tidak dapat diakses.';
  end if;
  update public.messages set read_at = now()
  where conversation_id = p_conversation_id and sender_id <> (select auth.uid()) and read_at is null;
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

create function public.mark_all_notifications_read()
returns integer language plpgsql security invoker set search_path = '' as $$
declare v_count integer;
begin
  update public.notifications set read_at = now()
  where user_id = (select auth.uid()) and read_at is null;
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

create function public.ensure_skill(p_name text)
returns uuid language plpgsql security definer set search_path = '' as $$
declare v_id uuid;
begin
  if auth.uid() is null then raise exception using errcode = '42501', message = 'Silakan login.'; end if;
  insert into public.skills(name) values (btrim(p_name))
  on conflict (lower(btrim(name))) do update set name = public.skills.name returning id into v_id;
  return v_id;
end;
$$;

create function public.invite_to_activity(p_activity_id uuid, p_user_ids uuid[])
returns integer language plpgsql security definer set search_path = '' as $$
declare v_user uuid; v_title text; v_count integer := 0;
begin
  if not koneksi_private.can_manage_activity(p_activity_id) then
    raise exception using errcode = '42501', message = 'Hanya pengelola kegiatan dapat mengundang anggota.';
  end if;
  select title into v_title from public.activities where id = p_activity_id and status = 'published';
  if not found then raise exception 'Kegiatan belum dipublikasikan.'; end if;
  if coalesce(cardinality(p_user_ids), 0) > 200 then raise exception 'Maksimal 200 penerima per panggilan.'; end if;
  for v_user in select s.user_id from public.profile_settings s
    where s.user_id = any(p_user_ids) and s.notify_activities and s.user_id <> (select auth.uid()) loop
    perform koneksi_private.emit_notification(v_user, auth.uid(), 'activities', 'activity_invitation',
      'Undangan kegiatan IKASI', v_title, 'activity', p_activity_id);
    v_count := v_count + 1;
  end loop;
  return v_count;
end;
$$;

create function koneksi_private.notify_publication()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_user uuid; v_actor uuid; v_category text; v_resource text;
begin
  if new.status <> 'published' then return new; end if;
  if tg_op = 'UPDATE' then
    if old.status = 'published' then return new; end if;
  end if;
  if tg_table_name = 'jobs' then
    v_actor := new.posted_by; v_category := 'career'; v_resource := 'job';
  else
    v_actor := new.created_by; v_category := 'activities'; v_resource := 'activity';
  end if;
  for v_user in select id from public.profiles where id <> v_actor loop
    if not exists (select 1 from public.notifications where user_id = v_user
      and event_type = v_resource || '_published' and resource_id = new.id) then
      perform koneksi_private.emit_notification(v_user, v_actor, v_category,
        v_resource || '_published', case v_resource when 'job' then 'Peluang karier baru'
          else 'Aktivitas IKASI baru' end, new.title, v_resource, new.id);
    end if;
  end loop;
  return new;
end;
$$;
create trigger koneksi_job_publication after insert or update on public.jobs
for each row execute function koneksi_private.notify_publication();
create trigger koneksi_activity_publication after insert or update on public.activities
for each row execute function koneksi_private.notify_publication();

-- View ini sengaja memakai hak pemilik untuk memproyeksikan kolom aman.
-- Predikat auth.uid() dan privasi diterapkan di view; profiles tetap privat.
create view public.member_directory with (security_barrier = true) as
select p.id, p.full_name, p.account_type, p.department_code, d.name as department_name,
  p.entry_year, p.graduation_year, p.city, p.bio, p.company, p.job_title,
  p.avatar_path, p.linkedin_url, p.portfolio_url, p.interests,
  coalesce((select array_agg(s.name order by s.name)
    from public.profile_skills ps join public.skills s on s.id = ps.skill_id
    where ps.user_id = p.id), '{}'::text[]) as skills,
  coalesce((select array_agg(ps.skill_id order by ps.skill_id)
    from public.profile_skills ps where ps.user_id = p.id), '{}'::uuid[]) as skill_ids,
  prefs.show_cv
from public.profiles p
join public.profile_settings prefs on prefs.user_id = p.id
left join public.departments d on d.code = p.department_code
where (select auth.uid()) is not null
  and (prefs.show_in_directory or p.id = (select auth.uid()));

create view public.mentor_directory with (security_barrier = true) as
select d.*, m.headline as mentor_headline, m.description as mentor_description, m.topics,
  m.is_available
from public.member_directory d join public.mentor_profiles m on m.user_id = d.id
where d.account_type = 'alumni' and (m.is_available or d.id = (select auth.uid()));

create view public.my_connections with (security_barrier = true) as
select c.id as connection_id, c.created_at as connected_since,
  p.id as member_id, p.full_name, p.avatar_path, p.account_type, p.job_title, p.company
from public.connection_requests c
join public.profiles p on p.id = case when c.sender_id = (select auth.uid())
  then c.recipient_id else c.sender_id end
where (select auth.uid()) in (c.sender_id, c.recipient_id) and c.status = 'accepted';

create view public.my_conversations with (security_barrier = true) as
select c.id, c.created_at, p.id as other_user_id, p.full_name as other_user_name,
  p.avatar_path as other_avatar_path,
  (select m.body from public.messages m where m.conversation_id = c.id
    order by m.created_at desc, m.id desc limit 1) as last_message,
  (select max(m.created_at) from public.messages m where m.conversation_id = c.id) as last_message_at,
  (select count(*) from public.messages m where m.conversation_id = c.id
    and m.sender_id <> (select auth.uid()) and m.read_at is null) as unread_count
from public.conversations c
join public.profiles p on p.id = case when c.member_one = (select auth.uid())
  then c.member_two else c.member_one end
where (select auth.uid()) in (c.member_one, c.member_two);

create view public.job_directory with (security_barrier = true) as
select j.*, p.full_name as referrer_name, p.avatar_path as referrer_avatar_path
from public.jobs j join public.profiles p on p.id = j.posted_by
where (select auth.uid()) is not null
  and (j.status in ('published', 'closed') or j.posted_by = (select auth.uid()));

create function public.search_members(
  p_query text default null, p_account_type text default null,
  p_entry_year smallint default null, p_company text default null,
  p_job_title text default null, p_skill_ids uuid[] default null,
  p_limit integer default 20, p_offset integer default 0)
returns setof public.member_directory language sql stable security invoker set search_path = '' as $$
  select d.* from public.member_directory d
  where (nullif(btrim(p_query), '') is null
    or d.full_name ilike '%' || p_query || '%'
    or d.company ilike '%' || p_query || '%'
    or d.job_title ilike '%' || p_query || '%'
    or array_to_string(d.skills, ' ') ilike '%' || p_query || '%')
    and (p_account_type is null or d.account_type = p_account_type)
    and (p_entry_year is null or d.entry_year = p_entry_year)
    and (p_company is null or d.company ilike '%' || p_company || '%')
    and (p_job_title is null or d.job_title ilike '%' || p_job_title || '%')
    and (coalesce(cardinality(p_skill_ids), 0) = 0 or d.skill_ids @> p_skill_ids)
  order by d.full_name, d.id
  limit greatest(1, least(coalesce(p_limit, 20), 100)) offset greatest(coalesce(p_offset, 0), 0);
$$;

create function public.get_my_account_summary()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v_result jsonb;
begin
  if auth.uid() is null then raise exception using errcode = '42501', message = 'Silakan login.'; end if;
  select jsonb_build_object('profile', to_jsonb(p), 'settings', to_jsonb(s),
    'email', u.email, 'email_verified', u.email_confirmed_at is not null,
    'permissions', jsonb_build_object('is_admin', koneksi_private.is_admin(),
      'can_publish_activities', koneksi_private.is_activity_contributor()),
    'profile_completion', round(100.0 * (
      (length(btrim(p.full_name)) > 0)::integer
      + (p.avatar_path is not null)::integer
      + (p.department_code is not null)::integer
      + (coalesce(p.entry_year, p.graduation_year) is not null)::integer
      + (nullif(btrim(p.bio), '') is not null)::integer
      + (nullif(btrim(p.city), '') is not null)::integer
      + exists (select 1 from public.profile_skills ps where ps.user_id = p.id)::integer
      + exists (select 1 from public.cv_documents cv where cv.user_id = p.id)::integer
    ) / 8)) into v_result
  from public.profiles p join public.profile_settings s on s.user_id = p.id
  join auth.users u on u.id = p.id where p.id = (select auth.uid());
  return v_result;
end;
$$;

create function public.accept_terms(p_version text)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then raise exception using errcode = '42501', message = 'Silakan login.'; end if;
  if p_version is null or length(btrim(p_version)) not between 1 and 50 then
    raise exception 'Versi kebijakan tidak valid.';
  end if;
  update public.profile_settings set terms_accepted_at = now(), terms_version = btrim(p_version)
  where user_id = (select auth.uid());
end;
$$;

-- Izin tabel dan RLS.
do $$
declare v_table text;
begin
  foreach v_table in array array[
    'profile_settings', 'education_history', 'experience_history', 'skills',
    'profile_skills', 'portfolios', 'portfolio_files', 'search_history',
    'mentor_profiles', 'mentor_slots', 'mentoring_requests', 'jobs', 'referral_requests',
    'activities', 'activity_photos', 'activity_links', 'connection_requests',
    'conversations', 'messages', 'notifications'] loop
    execute format('alter table public.%I enable row level security', v_table);
    execute format('revoke all on public.%I from public, anon, authenticated', v_table);
    execute format('grant select on public.%I to authenticated', v_table);
  end loop;
end;
$$;

alter table koneksi_private.member_permissions enable row level security;
alter table koneksi_private.schema_migrations enable row level security;
revoke all on all tables in schema koneksi_private from public, anon, authenticated;

revoke all on public.profiles from public, anon, authenticated;
grant select on public.profiles to authenticated;
grant update (full_name, nrp, department_code, entry_year, graduation_year, phone,
  city, bio, company, job_title, avatar_path, linkedin_url, portfolio_url, interests)
on public.profiles to authenticated;

grant update (show_in_directory, show_cv, allow_community_messages,
  notify_connections, notify_mentoring, notify_career, notify_activities, notify_email)
on public.profile_settings to authenticated;
create policy settings_own_read on public.profile_settings
for select to authenticated using (user_id = (select auth.uid()));
create policy settings_own_update on public.profile_settings
for update to authenticated using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

grant insert, delete on public.education_history, public.experience_history,
  public.profile_skills, public.portfolios, public.portfolio_files,
  public.search_history, public.mentor_profiles, public.mentor_slots,
  public.jobs, public.activities, public.activity_photos, public.activity_links to authenticated;
grant update (institution, degree, field_of_study, start_year, end_year, description)
  on public.education_history to authenticated;
grant update (position, organization, location, start_date, end_date, description)
  on public.experience_history to authenticated;
grant update (title, description, project_role, project_url, started_on,
  finished_on, technologies, is_published, is_featured) on public.portfolios to authenticated;
grant update (file_name, storage_path, mime_type, file_size, position)
  on public.portfolio_files to authenticated;
grant update (keyword, last_used_at) on public.search_history to authenticated;
grant update (headline, description, topics, is_available) on public.mentor_profiles to authenticated;
grant update (starts_at, ends_at, meeting_mode, is_open) on public.mentor_slots to authenticated;
grant update (title, company, location, employment_type, workplace, description,
  responsibilities, qualifications, benefits, application_url, closes_at,
  allows_referral, is_highlighted, status) on public.jobs to authenticated;
grant update (title, category, starts_at, ends_at, location, description, status)
  on public.activities to authenticated;
grant update (caption, position) on public.activity_photos to authenticated;
grant update (title, url, position) on public.activity_links to authenticated;
grant update (read_at) on public.notifications to authenticated;
grant delete on public.notifications to authenticated;

create policy education_read on public.education_history for select to authenticated
using (koneksi_private.can_view_member(user_id));
create policy education_own on public.education_history for all to authenticated
using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy experience_read on public.experience_history for select to authenticated
using (koneksi_private.can_view_member(user_id));
create policy experience_own on public.experience_history for all to authenticated
using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy skills_read on public.skills for select to authenticated using (true);
create policy profile_skills_read on public.profile_skills for select to authenticated
using (koneksi_private.can_view_member(user_id));
create policy profile_skills_own on public.profile_skills for all to authenticated
using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy portfolios_read on public.portfolios for select to authenticated
using (user_id = (select auth.uid()) or (is_published and koneksi_private.can_view_member(user_id)));
create policy portfolios_own on public.portfolios for all to authenticated
using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy portfolio_files_read on public.portfolio_files for select to authenticated
using (koneksi_private.can_view_portfolio(portfolio_id));
create policy portfolio_files_own on public.portfolio_files for all to authenticated
using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy search_history_own on public.search_history for all to authenticated
using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

create policy mentor_profiles_read on public.mentor_profiles for select to authenticated
using (user_id = (select auth.uid()) or (is_available and koneksi_private.can_view_member(user_id)));
create policy mentor_profiles_own on public.mentor_profiles for all to authenticated
using (user_id = (select auth.uid()) and koneksi_private.has_role('alumni'))
with check (user_id = (select auth.uid()) and koneksi_private.has_role('alumni'));
create policy mentor_slots_read on public.mentor_slots for select to authenticated
using (mentor_id = (select auth.uid()) or (koneksi_private.slot_is_available(id) and exists (
  select 1 from public.mentor_profiles m where m.user_id = mentor_id and m.is_available
    and koneksi_private.can_view_member(m.user_id))));
create policy mentor_slots_own on public.mentor_slots for all to authenticated
using (mentor_id = (select auth.uid()) and koneksi_private.has_role('alumni'))
with check (mentor_id = (select auth.uid()) and koneksi_private.has_role('alumni'));
create policy mentoring_participants on public.mentoring_requests for select to authenticated
using ((select auth.uid()) in (student_id, mentor_id));
create policy jobs_read on public.jobs for select to authenticated
using (status in ('published', 'closed') or posted_by = (select auth.uid()));
create policy jobs_own on public.jobs for all to authenticated
using (posted_by = (select auth.uid()) and koneksi_private.has_role('alumni'))
with check (posted_by = (select auth.uid()) and koneksi_private.has_role('alumni'));
create policy referrals_participants on public.referral_requests for select to authenticated
using ((select auth.uid()) in (student_id, alumni_id));

create policy activities_read on public.activities for select to authenticated
using (status = 'published'
  or (created_by = (select auth.uid()) and koneksi_private.is_activity_contributor())
  or koneksi_private.is_admin());
create policy activities_insert on public.activities for insert to authenticated
with check (created_by = (select auth.uid()) and koneksi_private.is_activity_contributor());
create policy activities_update on public.activities for update to authenticated
using (koneksi_private.can_manage_activity(id)) with check (koneksi_private.can_manage_activity(id));
create policy activities_delete on public.activities for delete to authenticated
using (koneksi_private.can_manage_activity(id));
create policy activity_photos_read on public.activity_photos for select to authenticated
using (exists (select 1 from public.activities a where a.id = activity_id
  and (a.status = 'published' or koneksi_private.can_manage_activity(a.id))));
create policy activity_photos_insert on public.activity_photos for insert to authenticated
with check (uploaded_by = (select auth.uid()) and koneksi_private.can_manage_activity(activity_id));
create policy activity_photos_update on public.activity_photos for update to authenticated
using (koneksi_private.can_manage_activity(activity_id))
with check (koneksi_private.can_manage_activity(activity_id));
create policy activity_photos_delete on public.activity_photos for delete to authenticated
using (koneksi_private.can_manage_activity(activity_id));
create policy activity_links_read on public.activity_links for select to authenticated
using (exists (select 1 from public.activities a where a.id = activity_id
  and (a.status = 'published' or koneksi_private.can_manage_activity(a.id))));
create policy activity_links_manage on public.activity_links for all to authenticated
using (koneksi_private.can_manage_activity(activity_id))
with check (koneksi_private.can_manage_activity(activity_id));

create policy connections_participants on public.connection_requests for select to authenticated
using ((select auth.uid()) in (sender_id, recipient_id));
create policy conversations_participants on public.conversations for select to authenticated
using ((select auth.uid()) in (member_one, member_two));
create policy messages_participants on public.messages for select to authenticated
using (koneksi_private.is_conversation_member(conversation_id));
create policy notifications_own on public.notifications for all to authenticated
using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

create policy koneksi_cv_shared_read on public.cv_documents for select to authenticated
using (koneksi_private.can_view_cv(user_id, storage_path));

revoke all on public.member_directory, public.mentor_directory,
  public.my_connections, public.my_conversations, public.job_directory from public, anon, authenticated;
grant select on public.member_directory, public.mentor_directory,
  public.my_connections, public.my_conversations, public.job_directory to authenticated;

revoke all on all functions in schema koneksi_private from public, anon, authenticated;
grant execute on function koneksi_private.has_role(text), koneksi_private.is_admin(),
  koneksi_private.is_activity_contributor(), koneksi_private.can_view_member(uuid),
  koneksi_private.can_manage_activity(uuid), koneksi_private.can_view_portfolio(uuid),
  koneksi_private.is_connected(uuid), koneksi_private.is_conversation_member(uuid),
  koneksi_private.slot_is_available(uuid),
  koneksi_private.can_view_cv(uuid, text), koneksi_private.can_read_asset(text, text),
  koneksi_private.can_write_asset(text, text) to authenticated;

do $$
declare v_function record;
begin
  for v_function in select p.proname, pg_get_function_identity_arguments(p.oid) as args
    from pg_proc p join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public' and p.proname = any(array[
      'request_mentoring', 'respond_mentoring', 'request_referral', 'respond_referral',
      'request_connection', 'respond_connection', 'send_message', 'mark_conversation_read',
      'mark_all_notifications_read', 'ensure_skill', 'invite_to_activity',
      'search_members', 'get_my_account_summary', 'accept_terms']) loop
    execute format('revoke all on function public.%I(%s) from public, anon, authenticated',
      v_function.proname, v_function.args);
    execute format('grant execute on function public.%I(%s) to authenticated',
      v_function.proname, v_function.args);
  end loop;
end;
$$;

-- Bucket privat. Akses unduh memakai session atau signed URL berumur pendek.
insert into storage.buckets(id, name, public, file_size_limit, allowed_mime_types)
values
  ('cv', 'cv', false, 10485760, array['application/pdf',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document']),
  ('avatars', 'avatars', false, 5242880, array['image/jpeg', 'image/png']),
  ('portfolios', 'portfolios', false, 10485760, array['application/pdf', 'image/jpeg', 'image/png']),
  ('activity-photos', 'activity-photos', false, 5242880, array['image/jpeg', 'image/png'])
on conflict (id) do update set public = excluded.public,
  file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

create policy koneksi_assets_read on storage.objects for select to authenticated
using (bucket_id in ('cv', 'avatars', 'portfolios', 'activity-photos')
  and koneksi_private.can_read_asset(bucket_id, name));
create policy koneksi_assets_insert on storage.objects for insert to authenticated
with check (bucket_id in ('avatars', 'portfolios', 'activity-photos')
  and koneksi_private.can_write_asset(bucket_id, name));
create policy koneksi_assets_update on storage.objects for update to authenticated
using (bucket_id in ('avatars', 'portfolios', 'activity-photos')
  and koneksi_private.can_write_asset(bucket_id, name))
with check (bucket_id in ('avatars', 'portfolios', 'activity-photos')
  and koneksi_private.can_write_asset(bucket_id, name));
create policy koneksi_assets_delete on storage.objects for delete to authenticated
using (bucket_id in ('avatars', 'portfolios', 'activity-photos')
  and split_part(name, '/', 1) = (select auth.uid()::text));

insert into koneksi_private.schema_migrations(version) values ('20261129_01');
notify pgrst, 'reload schema';
$koneksi_features$;
  elsif v_feature_count <> 7 then
    raise exception 'Struktur fitur belum lengkap. Migrasi dihentikan agar data yang sudah ada tetap aman.';
  end if;

  execute $koneksi_upgrade$
create or replace function public.set_my_profile_skills(p_names text[])
returns void language plpgsql security definer set search_path = '' as $$
declare v_user uuid := auth.uid(); v_name text; v_skill uuid;
begin
  if v_user is null then raise exception using errcode = '42501', message = 'Silakan masuk.'; end if;
  if cardinality(p_names) > 30 then raise exception 'Maksimal 30 keahlian.'; end if;
  perform 1 from public.profiles where id = v_user for update;
  delete from public.profile_skills where user_id = v_user;
  for v_name in select distinct btrim(n) from unnest(p_names) n where btrim(n) <> '' loop
    v_skill := public.ensure_skill(v_name);
    insert into public.profile_skills(user_id, skill_id) values(v_user, v_skill) on conflict do nothing;
  end loop;
end;
$$;
revoke all on function public.set_my_profile_skills(text[]) from public, anon;
grant execute on function public.set_my_profile_skills(text[]) to authenticated;

alter table public.mentoring_requests add column if not exists cv_file_name text;
alter table public.mentoring_requests add column if not exists cv_storage_path text;

create or replace function public.request_mentoring_with_cv(
  p_mentor_id uuid, p_goals text, p_preparation text default '',
  p_availability_notes text default '', p_slot_id uuid default null,
  p_proposed_start timestamptz default null, p_proposed_end timestamptz default null,
  p_cv_storage_path text default null)
returns uuid language plpgsql security definer set search_path = '' as $$
declare v_id uuid; v_cv public.cv_documents%rowtype;
begin
  if auth.uid() is null then raise exception using errcode = '42501', message = 'Silakan masuk.'; end if;
  select * into v_cv from public.cv_documents where user_id = auth.uid() and storage_path = p_cv_storage_path;
  if not found then raise exception 'CV tidak tersedia. Unggah ulang CV.'; end if;
  v_id := public.request_mentoring(p_mentor_id, p_goals, p_preparation,
    p_availability_notes, p_slot_id, p_proposed_start, p_proposed_end);
  update public.mentoring_requests set cv_file_name = v_cv.file_name,
    cv_storage_path = v_cv.storage_path where id = v_id;
  return v_id;
end;
$$;
revoke all on function public.request_mentoring_with_cv(uuid,text,text,text,uuid,timestamptz,timestamptz,text) from public, anon;
grant execute on function public.request_mentoring_with_cv(uuid,text,text,text,uuid,timestamptz,timestamptz,text) to authenticated;

create or replace function koneksi_private.can_view_cv(p_user uuid, p_path text)
returns boolean language sql stable security definer set search_path = '' as $$
  select auth.uid() is not null and (
    p_user = auth.uid()
    or exists (select 1 from public.profile_settings s where s.user_id = p_user and s.show_cv
      and koneksi_private.can_view_member(p_user)
      and exists (select 1 from public.cv_documents c where c.user_id = p_user and c.storage_path = p_path))
    or exists (select 1 from public.referral_requests r where r.student_id = p_user
      and r.alumni_id = auth.uid() and r.cv_storage_path = p_path and r.status in ('pending','in_review','approved'))
    or exists (select 1 from public.mentoring_requests r where r.student_id = p_user
      and r.mentor_id = auth.uid() and r.cv_storage_path = p_path and r.status in ('pending','accepted','completed'))
  );
$$;
notify pgrst, 'reload schema';
$koneksi_upgrade$;
end;
$koneksi_setup$;





insert into public.departments (code, name)
values ('ID', 'Inovasi Digital')
on conflict do nothing;

do $$
begin
  if not exists (
    select 1 from public.departments
    where code = 'ID' and name = 'Inovasi Digital'
  ) then
    raise exception 'Kode ID atau nama Inovasi Digital sudah dipakai dengan nilai yang berbeda.';
  end if;
end $$;




do $$
declare
  v_fresh boolean := not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'portfolios'
      and column_name = 'category');
begin
  if to_regclass('public.portfolios') is null
     or to_regclass('public.portfolio_files') is null then
    raise exception 'Tabel portfolios/portfolio_files belum ada. Jalankan setup.sql lebih dulu.';
  end if;

  alter table public.portfolios
    add column if not exists category text not null default 'Lainnya';
  alter table public.portfolios
    add column if not exists team text;
  alter table public.portfolios
    add column if not exists tools text[] not null default '{}';

  if v_fresh then
    update public.portfolios
       set category = technologies[1],
           technologies = coalesce(technologies[2:cardinality(technologies)], '{}')
     where cardinality(technologies) > 0
       and technologies[1] in ('UI/UX', 'Web Dev', 'Mobile Dev', 'Data', 'Lainnya');
  end if;
end;
$$;

do $$
begin
  if not exists (select 1 from pg_constraint where conname = 'portfolios_team_length') then
    alter table public.portfolios add constraint portfolios_team_length
      check (team is null or length(team) <= 120) not valid;
  end if;
  if not exists (select 1 from pg_constraint where conname = 'portfolios_category_length') then
    alter table public.portfolios add constraint portfolios_category_length
      check (length(btrim(category)) between 1 and 40) not valid;
  end if;
  if not exists (select 1 from pg_constraint where conname = 'portfolios_tools_count') then
    alter table public.portfolios add constraint portfolios_tools_count
      check (cardinality(tools) <= 20) not valid;
  end if;
  if not exists (select 1 from pg_constraint where conname = 'portfolios_technologies_count') then
    alter table public.portfolios add constraint portfolios_technologies_count
      check (cardinality(technologies) <= 20) not valid;
  end if;
  if not exists (select 1 from pg_constraint where conname = 'portfolio_files_image_only') then
    alter table public.portfolio_files add constraint portfolio_files_image_only
      check (mime_type in ('image/jpeg', 'image/png')) not valid;
  end if;
  if not exists (select 1 from pg_constraint where conname = 'portfolio_files_max_5mb') then
    alter table public.portfolio_files add constraint portfolio_files_max_5mb
      check (file_size <= 5242880) not valid;
  end if;
end;
$$;

grant insert, delete on public.portfolios to authenticated;
grant update (title, description, project_role, project_url, started_on,
  finished_on, category, team, tools, technologies, is_published, is_featured)
  on public.portfolios to authenticated;

update storage.buckets
   set file_size_limit = 5242880,
       allowed_mime_types = array['image/jpeg', 'image/png']
 where id = 'portfolios';

do $$
begin
  if to_regclass('koneksi_private.schema_migrations') is not null then
    insert into koneksi_private.schema_migrations(version)
    values ('20261214_01') on conflict do nothing;
  end if;
end;
$$;

notify pgrst, 'reload schema';

-- 20261208_03: sinkronisasi profil akun.


do $$
begin
  if to_regclass('public.profiles') is null
     or to_regclass('public.profile_settings') is null
     or to_regclass('public.departments') is null then
    raise exception 'Jalankan supabase/setup.sql untuk melengkapi struktur database terlebih dahulu.';
  end if;
end;
$$;

insert into public.departments(code, name) values ('SI', 'Sistem Informasi')
on conflict (code) do update set name = excluded.name;

create or replace function koneksi_private.ensure_profile(p_user uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_meta jsonb;
  v_nrp text;
  v_department text;
  v_entry smallint;
  v_graduation smallint;
begin
  select coalesce(raw_user_meta_data, '{}'::jsonb) into v_meta
  from auth.users where id = p_user;
  if not found then
    raise exception using errcode = '42501', message = 'Akun tidak ditemukan.';
  end if;
  v_nrp := nullif(btrim(v_meta ->> 'nrp'), '');
  if exists (select 1 from public.profiles where nrp = v_nrp and id <> p_user) then
    v_nrp := null;
  end if;
  select code into v_department from public.departments
    where code = v_meta ->> 'department_code';
  v_department := coalesce(v_department, 'SI');
  v_entry := koneksi_private.parse_year(v_meta ->> 'entry_year');
  v_graduation := koneksi_private.parse_year(v_meta ->> 'graduation_year');
  if v_graduation < v_entry then v_graduation := null; end if;

  insert into public.profiles(id, full_name, account_type, nrp,
    department_code, entry_year, graduation_year)
  values (p_user,
    coalesce(nullif(btrim(v_meta ->> 'full_name'), ''),
      nullif(btrim(v_meta ->> 'name'), ''), ''),
    case when v_meta ->> 'account_type' = 'alumni' then 'alumni' else 'mahasiswa' end,
    v_nrp, v_department, v_entry, v_graduation)
  on conflict (id) do update set
    full_name = coalesce(nullif(nullif(nullif(btrim(public.profiles.full_name), ''), '-'), '—'), excluded.full_name),
    nrp = coalesce(public.profiles.nrp, excluded.nrp),
    department_code = coalesce(public.profiles.department_code, excluded.department_code),
    entry_year = coalesce(public.profiles.entry_year,
      case when public.profiles.graduation_year is null
          or excluded.entry_year <= public.profiles.graduation_year
        then excluded.entry_year end),
    graduation_year = coalesce(public.profiles.graduation_year,
      case when coalesce(public.profiles.entry_year, excluded.entry_year) is null
          or excluded.graduation_year >= coalesce(public.profiles.entry_year, excluded.entry_year)
        then excluded.graduation_year end);

  insert into public.profile_settings(user_id) values (p_user)
    on conflict (user_id) do nothing;
  if v_meta ->> 'accepted_terms' = 'true' then
    update public.profile_settings set terms_accepted_at = now(),
      terms_version = coalesce(nullif(btrim(v_meta ->> 'terms_version'), ''), '2026-11')
    where user_id = p_user and terms_accepted_at is null;
  end if;
end;
$$;
revoke all on function koneksi_private.ensure_profile(uuid) from public, anon, authenticated;

create or replace function public.ensure_my_profile()
returns void language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then
    raise exception using errcode = '42501', message = 'Silakan masuk.';
  end if;
  perform koneksi_private.ensure_profile(auth.uid());
end;
$$;
revoke all on function public.ensure_my_profile() from public, anon, authenticated;
grant execute on function public.ensure_my_profile() to authenticated;

create or replace function public.koneksi_create_profile()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if exists (select 1 from public.profiles
      where nrp = nullif(btrim(new.raw_user_meta_data ->> 'nrp'), '') and id <> new.id) then
    raise exception using errcode = '23505', message = 'NRP sudah terdaftar.';
  end if;
  perform koneksi_private.ensure_profile(new.id);
  return new;
end;
$$;
revoke all on function public.koneksi_create_profile() from public, anon, authenticated;

do $$
declare v_user uuid;
begin
  for v_user in select id from auth.users loop
    perform koneksi_private.ensure_profile(v_user);
  end loop;
end;
$$;

create or replace function public.get_my_account_summary()
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_result jsonb;
begin
  if auth.uid() is null then raise exception using errcode = '42501', message = 'Silakan login.'; end if;
  perform koneksi_private.ensure_profile(auth.uid());
  select jsonb_build_object('profile', to_jsonb(p), 'settings', to_jsonb(s),
    'email', u.email, 'email_verified', u.email_confirmed_at is not null,
    'permissions', jsonb_build_object('is_admin', koneksi_private.is_admin(),
      'can_publish_activities', koneksi_private.is_activity_contributor()),
    'profile_completion', round(100.0 * (
      (length(btrim(p.full_name)) > 0)::integer
      + (p.avatar_path is not null)::integer
      + (p.department_code is not null)::integer
      + (coalesce(p.entry_year, p.graduation_year) is not null)::integer
      + (nullif(btrim(p.bio), '') is not null)::integer
      + (nullif(btrim(p.city), '') is not null)::integer
      + exists (select 1 from public.profile_skills ps where ps.user_id = p.id)::integer
      + exists (select 1 from public.cv_documents cv where cv.user_id = p.id)::integer
    ) / 8)) into v_result
  from public.profiles p join public.profile_settings s on s.user_id = p.id
  join auth.users u on u.id = p.id where p.id = (select auth.uid());
  return v_result;
end;
$$;

revoke all on function public.get_my_account_summary() from public, anon, authenticated;
grant execute on function public.get_my_account_summary() to authenticated;

insert into koneksi_private.schema_migrations(version) values ('20261208_03')
on conflict do nothing;

notify pgrst, 'reload schema';
commit;
