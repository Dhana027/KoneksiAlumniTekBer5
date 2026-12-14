select column_name, data_type, is_nullable, column_default
from information_schema.columns
where table_schema = 'public' and table_name = 'portfolios'
  and column_name in ('category', 'team', 'tools', 'technologies')
order by column_name;

select column_name, privilege_type
from information_schema.column_privileges
where table_schema = 'public' and table_name = 'portfolios'
  and grantee = 'authenticated' and privilege_type = 'UPDATE'
  and column_name in ('category', 'team', 'tools', 'technologies')
order by column_name;

select id, file_size_limit, allowed_mime_types from storage.buckets where id = 'portfolios';

select o.name, o.created_at
from storage.objects o
where o.bucket_id = 'portfolios'
  and not exists (select 1 from public.portfolio_files f where f.storage_path = o.name)
order by o.created_at desc;

select f.id, f.portfolio_id, f.storage_path
from public.portfolio_files f
where not exists (
  select 1 from storage.objects o
  where o.bucket_id = 'portfolios' and o.name = f.storage_path);

select portfolio_id, count(*) as jumlah_gambar
from public.portfolio_files
group by portfolio_id
having count(*) > 3;

select id, title, category, technologies
from public.portfolios
where category = 'Lainnya'
  and technologies[1] in ('UI/UX', 'Web Dev', 'Mobile Dev', 'Data');