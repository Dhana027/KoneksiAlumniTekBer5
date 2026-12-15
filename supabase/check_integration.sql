with expected(kind, name) as (values
  ('table', 'public.departments'), ('table', 'public.profiles'),
  ('table', 'public.profile_settings'), ('table', 'public.profile_skills'),
  ('table', 'public.skills'), ('table', 'public.cv_documents'),
  ('table', 'public.portfolios'), ('table', 'public.portfolio_files'),
  ('table', 'public.mentor_profiles'), ('table', 'public.mentor_slots'),
  ('table', 'public.mentoring_requests'), ('table', 'public.jobs'),
  ('table', 'public.referral_requests'), ('table', 'public.activities'),
  ('table', 'public.activity_photos'), ('table', 'public.activity_links'),
  ('table', 'public.notifications'), ('table', 'public.search_history'),
  ('table', 'public.connection_requests'), ('table', 'public.conversations'),
  ('table', 'public.messages'), ('view', 'public.member_directory'),
  ('view', 'public.mentor_directory'), ('view', 'public.job_directory'),
  ('view', 'public.my_connections'), ('view', 'public.my_conversations'),
  ('function', 'public.get_my_account_summary()'),
  ('function', 'public.ensure_my_profile()'),
  ('function', 'public.set_my_profile_skills(text[])'),
  ('function', 'public.accept_terms(text)')
)
select kind, name,
  case when kind = 'function'
    then to_regprocedure(name) is not null
    else to_regclass(name) is not null end as ready
from expected order by kind, name;

with required_functions(name) as (values
  ('accept_terms'),
  ('ensure_my_profile'),
  ('ensure_skill'),
  ('get_my_account_summary'),
  ('mark_all_notifications_read'),
  ('mark_conversation_read'),
  ('request_connection'),
  ('request_mentoring'),
  ('request_mentoring_with_cv'),
  ('request_referral'),
  ('respond_connection'),
  ('respond_mentoring'),
  ('respond_referral'),
  ('search_members'),
  ('send_message'),
  ('set_my_profile_skills')
)
select name, exists (
  select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
  where n.nspname = 'public' and p.proname = required_functions.name
) as ready
from required_functions order by name;

select 'Inovasi Digital' as name, exists (select 1 from public.departments where code='ID' and name='Inovasi Digital') as ready
union all select 'Portofolio', count(*) = 4 from information_schema.columns where table_schema='public' and table_name='portfolios' and column_name in ('team','tools','technologies','category')
union all select 'Koneksi', to_regprocedure('public.ensure_my_profile()') is not null;
