begin;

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

commit;
