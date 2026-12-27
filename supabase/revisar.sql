-- Read-only check: that each table is locked to its own person, and how the project is doing. It changes nothing
-- and reads nobody's content.
with t as (
  select c.oid, c.relname, c.relrowsecurity rls
  from pg_class c join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public' and c.relkind in ('r','p')
), p as (
  select tablename, policyname, coalesce(qual,'') || coalesce(with_check,'') cond, roles::text roles
  from pg_policies where schemaname = 'public'
)
select 1 orden, case when rls then '✅' else '❌' end estado,
  'Candado de ' || relname revision, case when rls then 'puesto' else 'SIN CANDADO: cualquiera podría leerla' end detalle from t
union all
select 2, case when cond like '%auth.uid()%' and cond !~* '\mor\M' then '✅' else '❌' end,
  'Regla de ' || tablename, policyname || ' ' || roles || ' ' || cond from p
union all
select 3, case when to_regclass('public.' || x) is null then '⚠️' else '✅' end, 'Existe ' || x, ''
from unnest(array['stoic_data','stoic_backups','push_subs','push_sent','procrastination_time']) x
union all
select 4, case when pg_database_size(current_database()) < 400*1024*1024 then '✅' else '⚠️' end,
  'Espacio usado', pg_size_pretty(pg_database_size(current_database())) || ' de 500 MB'
union all
select 5, 'ℹ️', 'Cuentas creadas', count(*) || ' (' || count(*) filter (where email_confirmed_at is null) || ' sin confirmar correo)' from auth.users
order by 1, 2 desc, 3;
