begin;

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
commit;