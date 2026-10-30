-- Cluster-global prerequisite. Database-scoped pg-delta does not manage roles/membership.
do $$ begin
  if not exists(select 1 from pg_catalog.pg_roles where rolname='sheet_api') then
    create role sheet_api nologin nobypassrls;
  end if;
end $$;
grant sheet_api to postgres;
