begin;

alter table public.portfolios add column if not exists category text not null default 'Lainnya';
alter table public.portfolios add column if not exists team text;
alter table public.portfolios add column if not exists tools text[] not null default '{}';

-- Pisahkan kategori lama dari keahlian tanpa menghapus keahlian lain.
update public.portfolios set category = technologies[1],
  technologies = technologies[2:cardinality(technologies)]
where category = 'Lainnya' and technologies[1] in ('UI/UX','Web Dev','Mobile Dev','Data','Lainnya');

grant update(category, team, tools) on public.portfolios to authenticated;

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
commit;
