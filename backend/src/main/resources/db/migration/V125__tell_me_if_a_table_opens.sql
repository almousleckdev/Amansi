create table booking.table_watch (
    id uuid primary key,
    customer_id uuid not null,
    business_id uuid not null,
    location_id uuid not null,
    business_name text not null,
    location_name text not null,
    day date not null,
    party_size integer not null check (party_size between 1 and 1000),
    from_time time not null,
    until_time time not null,
    created_at timestamptz not null,
    checked_at timestamptz,
    opening_at timestamptz,
    alerts integer not null default 0 check (alerts between 0 and 3),
    constraint table_watch_hours check (until_time >= from_time),
    constraint table_watch_once_a_day unique (customer_id, location_id, day)
);

create index table_watch_location_day_idx on booking.table_watch (location_id, day);
create index table_watch_business_id_idx on booking.table_watch (business_id);
create index table_watch_to_check_idx on booking.table_watch (checked_at nulls first);
create index table_watch_day_idx on booking.table_watch (day);

alter table booking.table_watch enable row level security;
alter table booking.table_watch force row level security;

create policy table_watch_tenant_read on booking.table_watch
    for select
    using (business_id = nullif(current_setting('app.current_business_id', true), '')::uuid);

create policy table_watch_customer_isolation on booking.table_watch
    using (customer_id = nullif(current_setting('app.customer_id', true), '')::uuid)
    with check (customer_id = nullif(current_setting('app.customer_id', true), '')::uuid);

grant select, insert, update, delete on booking.table_watch to amansi_app;
grant select, update, delete on booking.table_watch to amansi_admin;
