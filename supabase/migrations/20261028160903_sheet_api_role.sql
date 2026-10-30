-- Cluster prerequisite generated with CLI migration new; mirrors supabase/roles.sql.
-- Tables, functions, grants and policies are generated from schemas/ afterward.
do $$ begin
  if not exists(select 1 from pg_catalog.pg_roles where rolname='sheet_api') then
    create role sheet_api nologin nobypassrls;
  end if;
end $$;
grant sheet_api to postgres;
