-- Check embedding dimension before committing schema SQL
select
  a.attname as column_name, -- Column name
  format_type(a.atttypid, a.atttypmod) as column_type -- Full Postgres type, example vector(768)
from pg_attribute a -- Column catalog
join pg_class c on c.oid = a.attrelid -- Table catalog
where c.relname = 'day14_finance_docs' -- Finance docs table
  and a.attname = 'embedding'; -- Embedding column only
