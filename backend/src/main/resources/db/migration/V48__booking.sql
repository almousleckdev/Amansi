create schema if not exists booking authorization amansi_app;
grant usage on schema booking to amansi_app;

create table booking.booking (
    id uuid primary key,
    customer_id uuid not null,
    business_id uuid not null,
    location_id uuid not null,
    business_display_name text not null,
    location_name text not null,
    starts_at timestamptz not null,
    slot_start timestamptz not null,
    party_size integer not null check (party_size >= 1),
    occasion text not null,
    note text check (note is null or char_length(note) <= 500),
    contact_phone text not null,
    status text not null check (status in ('PENDING', 'ACCEPTED', 'DECLINED', 'CANCELLED')),
    reason text check (reason is null or char_length(reason) <= 200),
    responded_at timestamptz,
    created_at timestamptz not null,
    updated_at timestamptz not null
);

create index booking_customer_starts_idx on booking.booking (customer_id, starts_at desc);
create index booking_business_starts_idx on booking.booking (business_id, starts_at);
create index booking_location_slot_idx on booking.booking (location_id, slot_start) where status = 'ACCEPTED';
create unique index booking_one_open_per_customer_slot_idx
    on booking.booking (customer_id, location_id, slot_start)
    where status in ('PENDING', 'ACCEPTED');

create table booking.booking_item (
    id uuid primary key,
    booking_id uuid not null references booking.booking (id),
    business_id uuid not null,
    product_id uuid not null,
    product_name text not null,
    unit_price_minor_units bigint not null,
    currency text not null,
    quantity integer not null check (quantity between 1 and 20),
    position integer not null
);

create index booking_item_booking_idx on booking.booking_item (booking_id);

create table booking.booking_item_option (
    id uuid primary key,
    booking_item_id uuid not null references booking.booking_item (id),
    business_id uuid not null,
    option_id uuid not null,
    option_name text not null,
    price_delta_minor_units bigint not null
);

create index booking_item_option_item_idx on booking.booking_item_option (booking_item_id);

alter table booking.booking enable row level security;
alter table booking.booking force row level security;
alter table booking.booking_item enable row level security;
alter table booking.booking_item force row level security;
alter table booking.booking_item_option enable row level security;
alter table booking.booking_item_option force row level security;

create policy booking_tenant_isolation on booking.booking
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy booking_customer_isolation on booking.booking
    using (
        case
            when current_setting('app.customer_id', true) = '' then false
            else customer_id = current_setting('app.customer_id', true)::uuid
        end
    );

create policy booking_item_tenant_isolation on booking.booking_item
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy booking_item_customer_isolation on booking.booking_item
    using (
        exists (
            select 1 from booking.booking b
            where b.id = booking_item.booking_id and b.business_id = booking_item.business_id)
    );

create policy booking_item_option_tenant_isolation on booking.booking_item_option
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy booking_item_option_customer_isolation on booking.booking_item_option
    using (
        exists (
            select 1 from booking.booking_item i
            where i.id = booking_item_option.booking_item_id and i.business_id = booking_item_option.business_id)
    );

grant select, insert, update, delete on
    booking.booking, booking.booking_item, booking.booking_item_option
    to amansi_app;

grant usage on schema booking to amansi_admin;
grant select on booking.booking to amansi_admin;
