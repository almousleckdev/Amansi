create extension if not exists pgcrypto;

create table tenant_isolation_probe (
    id uuid primary key,
    business_id uuid not null,
    label text not null
);

create index tenant_isolation_probe_business_id_idx on tenant_isolation_probe (business_id);

alter table tenant_isolation_probe enable row level security;
alter table tenant_isolation_probe force row level security;

create policy tenant_isolation_probe_isolation on tenant_isolation_probe
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

grant select, insert, update, delete on tenant_isolation_probe to amansi_app;
grant select, insert, update, delete on tenant_isolation_probe to amansi_admin;
