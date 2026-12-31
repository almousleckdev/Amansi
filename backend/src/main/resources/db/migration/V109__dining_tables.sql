create extension if not exists btree_gist;

create table vendormanagement.dining_table (
    id uuid primary key,
    business_id uuid not null,
    location_id uuid not null references vendormanagement.location (id),
    number integer not null check (number between 1 and 999),
    seats integer not null check (seats between 1 and 20),
    area text check (area is null or char_length(area) between 1 and 40),
    active boolean not null
);

create index dining_table_business_id_idx on vendormanagement.dining_table (business_id);
create index dining_table_location_idx on vendormanagement.dining_table (location_id, number);
create unique index dining_table_number_idx on vendormanagement.dining_table (location_id, number) where active;

alter table vendormanagement.dining_table enable row level security;
alter table vendormanagement.dining_table force row level security;

create policy dining_table_isolation on vendormanagement.dining_table
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy dining_table_storefront_read on vendormanagement.dining_table
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and exists (
            select 1 from vendormanagement.location l
            where l.id = dining_table.location_id and l.business_id = dining_table.business_id)
    );

grant select, insert, update on vendormanagement.dining_table to amansi_app;

create table booking.booking_table (
    booking_id uuid not null references booking.booking (id),
    table_id uuid not null,
    business_id uuid not null,
    starts_at timestamptz not null,
    ends_at timestamptz not null,
    held boolean not null default true,
    primary key (booking_id, table_id),
    check (ends_at > starts_at),
    constraint booking_table_once_at_a_time
        exclude using gist (table_id with =, tstzrange(starts_at, ends_at) with &&) where (held)
);

create index booking_table_business_id_idx on booking.booking_table (business_id);

alter table booking.booking_table enable row level security;
alter table booking.booking_table force row level security;

create policy booking_table_tenant_isolation on booking.booking_table
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy booking_table_customer_isolation on booking.booking_table
    using (
        exists (
            select 1 from booking.booking b
            where b.id = booking_table.booking_id and b.business_id = booking_table.business_id)
    );

grant select, insert, update, delete on booking.booking_table to amansi_app;
grant select on booking.booking_table to amansi_admin;
