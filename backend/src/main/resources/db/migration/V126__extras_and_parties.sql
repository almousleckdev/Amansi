create table booking.extra_offer (
    id uuid primary key,
    business_id uuid not null,
    location_id uuid not null,
    name text not null check (char_length(name) between 1 and 60),
    price_minor_units bigint not null check (price_minor_units >= 0),
    currency text not null,
    days_ahead integer not null check (days_ahead between 0 and 14),
    position integer not null
);

create index extra_offer_location_idx on booking.extra_offer (location_id, position);
create index extra_offer_business_id_idx on booking.extra_offer (business_id);

create table booking.booking_extra (
    booking_id uuid not null references booking.booking (id),
    extra_id uuid not null,
    business_id uuid not null,
    name text not null,
    price_minor_units bigint not null check (price_minor_units >= 0),
    currency text not null,
    position integer not null,
    primary key (booking_id, extra_id)
);

create index booking_extra_business_id_idx on booking.booking_extra (business_id);

create table booking.party_request (
    id uuid primary key,
    customer_id uuid not null,
    business_id uuid not null,
    location_id uuid not null,
    business_display_name text not null,
    location_name text not null,
    starts_at timestamptz not null,
    party_size integer not null check (party_size between 2 and 200),
    occasion text not null,
    message text check (message is null or char_length(message) <= 500),
    contact_phone text not null,
    status text not null check (status in ('WAITING', 'PROPOSED', 'ACCEPTED', 'DECLINED', 'CANCELLED', 'EXPIRED')),
    reason text check (reason is null or char_length(reason) <= 200),
    closes_at timestamptz not null,
    restaurant_reminded_at timestamptz,
    proposal_id uuid,
    proposed_starts_at timestamptz,
    included text check (included is null or char_length(included) between 1 and 500),
    price_per_person_minor_units bigint check (price_per_person_minor_units >= 0),
    currency text,
    whole_address boolean not null default false,
    booking_id uuid references booking.booking (id),
    created_at timestamptz not null,
    updated_at timestamptz not null,
    constraint party_request_proposal_is_complete check (
        (proposal_id is null) = (proposed_starts_at is null) and (proposal_id is null) = (included is null)
        and (price_per_person_minor_units is null) = (currency is null)
        and (proposal_id is not null or (price_per_person_minor_units is null and not whole_address))),
    constraint party_request_is_proposed check (status not in ('PROPOSED', 'ACCEPTED') or proposal_id is not null),
    constraint party_request_accepted_has_a_booking check ((status = 'ACCEPTED') = (booking_id is not null))
);

create unique index party_request_once_idx on booking.party_request (customer_id, location_id, starts_at)
    where status in ('WAITING', 'PROPOSED');
create unique index party_request_booking_idx on booking.party_request (booking_id) where booking_id is not null;
create index party_request_business_idx on booking.party_request (business_id, starts_at);
create index party_request_open_idx on booking.party_request (closes_at) where status in ('WAITING', 'PROPOSED');

create table booking.party_extra (
    party_id uuid not null references booking.party_request (id) on delete cascade,
    extra_id uuid not null,
    business_id uuid not null,
    name text not null,
    price_minor_units bigint not null check (price_minor_units >= 0),
    currency text not null,
    position integer not null,
    primary key (party_id, extra_id)
);

create index party_extra_business_id_idx on booking.party_extra (business_id);

create table booking.party_table (
    party_id uuid not null references booking.party_request (id) on delete cascade,
    table_id uuid not null,
    business_id uuid not null,
    primary key (party_id, table_id)
);

create index party_table_business_id_idx on booking.party_table (business_id);

alter table booking.extra_offer enable row level security;
alter table booking.extra_offer force row level security;
alter table booking.booking_extra enable row level security;
alter table booking.booking_extra force row level security;
alter table booking.party_request enable row level security;
alter table booking.party_request force row level security;
alter table booking.party_extra enable row level security;
alter table booking.party_extra force row level security;
alter table booking.party_table enable row level security;
alter table booking.party_table force row level security;

create policy extra_offer_isolation on booking.extra_offer
    using (business_id = nullif(current_setting('app.current_business_id', true), '')::uuid);
create policy extra_offer_storefront_read on booking.extra_offer
    for select
    using (current_setting('app.storefront', true) = 'on');

create policy booking_extra_tenant_isolation on booking.booking_extra
    using (business_id = nullif(current_setting('app.current_business_id', true), '')::uuid);
create policy booking_extra_customer_isolation on booking.booking_extra
    using (
        exists (
            select 1 from booking.booking b
            where b.id = booking_extra.booking_id and b.business_id = booking_extra.business_id)
    );

create policy party_request_tenant_isolation on booking.party_request
    using (business_id = nullif(current_setting('app.current_business_id', true), '')::uuid);
create policy party_request_customer_isolation on booking.party_request
    using (customer_id = nullif(current_setting('app.customer_id', true), '')::uuid);

create policy party_extra_tenant_isolation on booking.party_extra
    using (business_id = nullif(current_setting('app.current_business_id', true), '')::uuid);
create policy party_extra_customer_isolation on booking.party_extra
    using (
        exists (
            select 1 from booking.party_request p
            where p.id = party_extra.party_id and p.business_id = party_extra.business_id)
    );

create policy party_table_tenant_isolation on booking.party_table
    using (business_id = nullif(current_setting('app.current_business_id', true), '')::uuid);
create policy party_table_customer_isolation on booking.party_table
    for select
    using (
        exists (
            select 1 from booking.party_request p
            where p.id = party_table.party_id and p.business_id = party_table.business_id)
    );

grant select, insert, update, delete on
    booking.extra_offer, booking.booking_extra, booking.party_request, booking.party_extra, booking.party_table
    to amansi_app;
grant select, update, delete on booking.party_request to amansi_admin;
