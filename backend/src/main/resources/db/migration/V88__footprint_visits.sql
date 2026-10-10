create schema if not exists footprint authorization amansi_app;
grant usage on schema footprint to amansi_app;

create table footprint.visit (
    customer_id uuid not null,
    business_id uuid not null,
    last_viewed_at timestamptz not null,
    primary key (customer_id, business_id)
);

create index footprint_visit_customer_idx on footprint.visit (customer_id, last_viewed_at desc);

grant select, insert, update, delete on footprint.visit to amansi_app;

grant usage on schema footprint to amansi_admin;
grant select, delete on footprint.visit to amansi_admin;
