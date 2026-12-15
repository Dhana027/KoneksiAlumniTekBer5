begin;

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
