create table vendormanagement.table_service (
    location_id uuid primary key references vendormanagement.location (id),
    business_id uuid not null,
    ordering_enabled boolean not null
);

create index table_service_business_id_idx on vendormanagement.table_service (business_id);

create table vendormanagement.cash_policy (
    business_id uuid primary key references vendormanagement.business (id),
    staff_may_collect boolean not null
);

alter table vendormanagement.table_service enable row level security;
alter table vendormanagement.table_service force row level security;
alter table vendormanagement.cash_policy enable row level security;
alter table vendormanagement.cash_policy force row level security;

create policy table_service_isolation on vendormanagement.table_service
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy table_service_storefront_read on vendormanagement.table_service
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and exists (
            select 1 from vendormanagement.location l
            where l.id = table_service.location_id and l.business_id = table_service.business_id)
    );

create policy cash_policy_isolation on vendormanagement.cash_policy
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

grant select, insert, update on vendormanagement.table_service, vendormanagement.cash_policy to amansi_app;

create table cartordering.table_visit (
    id uuid primary key,
    business_id uuid not null,
    location_id uuid not null,
    table_id uuid not null,
    table_number integer not null,
    customer_id uuid not null,
    business_display_name text not null,
    location_name text not null,
    party_size integer not null check (party_size between 1 and 20),
    opened_at timestamptz not null,
    closed_at timestamptz,
    outcome text check (outcome in ('SETTLED', 'LEFT_UNPAID', 'NOTHING_ORDERED')),
    unpaid_minor_units bigint not null default 0 check (unpaid_minor_units >= 0),
    close_reason text,
    closed_by uuid,
    constraint table_visit_closing check ((closed_at is null) = (outcome is null)),
    constraint table_visit_unpaid check (
        case when outcome = 'LEFT_UNPAID'
            then unpaid_minor_units > 0 and close_reason is not null and closed_by is not null
            else unpaid_minor_units = 0 end)
);

create unique index table_visit_one_open_per_table on cartordering.table_visit (table_id) where closed_at is null;
create unique index table_visit_one_open_per_customer
    on cartordering.table_visit (location_id, customer_id) where closed_at is null;
create index table_visit_business_closed_idx on cartordering.table_visit (business_id, closed_at desc);
create index table_visit_customer_idx on cartordering.table_visit (customer_id, opened_at desc);

alter table cartordering.orders
    add column kind text not null default 'DELIVERY',
    add column payment_method text not null default 'APP',
    add column visit_id uuid references cartordering.table_visit (id),
    add column served_at timestamptz,
    alter column delivery_latitude drop not null,
    alter column delivery_longitude drop not null,
    alter column delivery_landmark drop not null,
    alter column distance_meters drop not null;

alter table cartordering.orders add constraint orders_kind_shape check (
    (kind = 'DELIVERY' and payment_method = 'APP' and visit_id is null and served_at is null
        and delivery_latitude is not null and delivery_longitude is not null and delivery_landmark is not null
        and distance_meters is not null and status <> 'SERVED')
    or
    (kind = 'TABLE' and payment_method in ('APP', 'CASH') and visit_id is not null
        and delivery_latitude is null and delivery_longitude is null and delivery_landmark is null
        and delivery_label is null and delivery_note is null and delivery_recipient_name is null
        and delivery_recipient_phone is null and delivery_street is null and delivery_neighborhood is null
        and delivery_city is null and delivery_building_details is null and distance_meters is null
        and delivery_fee_minor_units = 0 and commission_minor_units = 0 and driver_fee_minor_units = 0
        and discount_minor_units = 0 and total_minor_units = subtotal_minor_units
        and status in ('PENDING_PAYMENT', 'PLACED', 'ACCEPTED', 'PREPARING', 'SERVED', 'REJECTED', 'CANCELLED')
        and (payment_method = 'APP' or status <> 'PENDING_PAYMENT'))
);

create index orders_visit_id_idx on cartordering.orders (visit_id) where visit_id is not null;
create index orders_table_waiting_idx on cartordering.orders (business_id, placed_at)
    where kind = 'TABLE' and status in ('PLACED', 'ACCEPTED', 'PREPARING');

create table cartordering.cash_collection (
    id uuid primary key,
    business_id uuid not null,
    visit_id uuid not null references cartordering.table_visit (id),
    amount_minor_units bigint not null check (amount_minor_units > 0),
    tendered_minor_units bigint check (tendered_minor_units >= amount_minor_units),
    currency text not null,
    collected_by uuid not null,
    collected_at timestamptz not null,
    request_id uuid not null,
    constraint cash_collection_request unique (visit_id, request_id)
);

create index cash_collection_business_idx on cartordering.cash_collection (business_id, collected_at);

create table cartordering.cash_collection_order (
    collection_id uuid not null references cartordering.cash_collection (id),
    order_id uuid not null references cartordering.orders (id),
    business_id uuid not null,
    primary key (collection_id, order_id)
);

create index cash_collection_order_order_idx on cartordering.cash_collection_order (order_id);

create table cartordering.cash_reversal (
    collection_id uuid primary key references cartordering.cash_collection (id),
    business_id uuid not null,
    reason text not null,
    reversed_by uuid not null,
    reversed_at timestamptz not null
);

create index cash_reversal_business_idx on cartordering.cash_reversal (business_id, reversed_at);

alter table cartordering.table_visit enable row level security;
alter table cartordering.table_visit force row level security;
alter table cartordering.cash_collection enable row level security;
alter table cartordering.cash_collection force row level security;
alter table cartordering.cash_collection_order enable row level security;
alter table cartordering.cash_collection_order force row level security;
alter table cartordering.cash_reversal enable row level security;
alter table cartordering.cash_reversal force row level security;

create policy table_visit_tenant_isolation on cartordering.table_visit
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy table_visit_customer_isolation on cartordering.table_visit
    using (
        case
            when current_setting('app.customer_id', true) = '' then false
            else customer_id = current_setting('app.customer_id', true)::uuid
        end
    );

create policy cash_collection_tenant_isolation on cartordering.cash_collection
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy cash_collection_order_tenant_isolation on cartordering.cash_collection_order
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy cash_reversal_tenant_isolation on cartordering.cash_reversal
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

grant select, insert, update on cartordering.table_visit to amansi_app;
grant select, update on cartordering.table_visit to amansi_admin;
grant select, insert on cartordering.cash_collection, cartordering.cash_collection_order, cartordering.cash_reversal to amansi_app;
grant select on cartordering.cash_collection, cartordering.cash_collection_order, cartordering.cash_reversal to amansi_admin;

alter table notifications.order_ring add column type text not null default 'NEW_ORDER';
