select format('create role amansi_app with login password %L', :'app_password')
where not exists (select 1 from pg_roles where rolname = 'amansi_app')
\gexec

select format('create role amansi_admin with login password %L bypassrls', :'admin_password')
where not exists (select 1 from pg_roles where rolname = 'amansi_admin')
\gexec

select format('alter role amansi_app with password %L', :'app_password')
\gexec

select format('alter role amansi_admin with password %L', :'admin_password')
\gexec
