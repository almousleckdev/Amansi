create table deliverydispatch.delivery_task (
    id uuid primary key,
    order_id uuid not null unique,
    business_id uuid not null,
    customer_id uuid not null,
    order_reference text not null,
    status text not null check (status in (
        'UNASSIGNED', 'ASSIGNED', 'EN_ROUTE_TO_VENDOR', 'ARRIVED_AT_VENDOR', 'PICKED_UP',
        'EN_ROUTE_TO_CUSTOMER', 'ARRIVED_AT_CUSTOMER', 'DELIVERED', 'DISPATCH_FAILED')),
    driver_id uuid,
    delivery_code text not null,
    delivery_code_failures integer not null default 0,
    offers_made integer not null default 0,
    pickup_name text not null,
    pickup_address text not null,
    pickup_phone text,
    pickup_latitude double precision not null,
    pickup_longitude double precision not null,
    dropoff_landmark text not null,
    dropoff_street text,
    dropoff_neighborhood text,
    dropoff_city text,
    dropoff_building_details text,
    dropoff_note text,
    dropoff_latitude double precision not null,
    dropoff_longitude double precision not null,
    recipient_name text,
    recipient_phone text,
    item_count integer not null,
    delivery_distance_meters bigint not null,
    delivery_fee_minor_units bigint not null,
    driver_earning_minor_units bigint not null,
    currency text not null,
    created_at timestamptz not null,
    assigned_at timestamptz,
    en_route_to_vendor_at timestamptz,
    arrived_at_vendor_at timestamptz,
    picked_up_at timestamptz,
    en_route_to_customer_at timestamptz,
    arrived_at_customer_at timestamptz,
    delivered_at timestamptz,
    dispatch_failed_at timestamptz,
    updated_at timestamptz not null,
    version bigint not null default 0,
    check ((status in ('UNASSIGNED', 'DISPATCH_FAILED')) = (driver_id is null))
);

create index delivery_task_driver_status_idx on deliverydispatch.delivery_task (driver_id, status);
create index delivery_task_status_created_idx on deliverydispatch.delivery_task (status, created_at);
create unique index delivery_task_one_active_per_driver_idx
    on deliverydispatch.delivery_task (driver_id)
    where status not in ('UNASSIGNED', 'DISPATCH_FAILED', 'DELIVERED');

create table deliverydispatch.delivery_offer (
    id uuid primary key,
    delivery_task_id uuid not null references deliverydispatch.delivery_task (id),
    driver_id uuid not null,
    status text not null check (status in ('PENDING', 'ACCEPTED', 'DECLINED', 'EXPIRED', 'WITHDRAWN')),
    pickup_distance_meters bigint not null,
    offered_at timestamptz not null,
    expires_at timestamptz not null,
    responded_at timestamptz
);

create index delivery_offer_driver_pending_idx on deliverydispatch.delivery_offer (driver_id) where status = 'PENDING';
create index delivery_offer_task_idx on deliverydispatch.delivery_offer (delivery_task_id, status);
create index delivery_offer_pending_expiry_idx on deliverydispatch.delivery_offer (expires_at) where status = 'PENDING';
create unique index delivery_offer_one_pending_per_task_idx
    on deliverydispatch.delivery_offer (delivery_task_id) where status = 'PENDING';

create table deliverydispatch.delivery_assignment (
    id uuid primary key,
    delivery_task_id uuid not null references deliverydispatch.delivery_task (id),
    driver_id uuid not null,
    outcome text not null check (outcome in ('IN_PROGRESS', 'DELIVERED', 'RELEASED')),
    release_reason text,
    assigned_at timestamptz not null,
    ended_at timestamptz
);

create index delivery_assignment_driver_idx on deliverydispatch.delivery_assignment (driver_id, outcome, assigned_at desc);
create unique index delivery_assignment_one_open_per_task_idx
    on deliverydispatch.delivery_assignment (delivery_task_id) where outcome = 'IN_PROGRESS';

grant usage on schema deliverydispatch to amansi_app, amansi_admin;
grant select, insert, update, delete on
    deliverydispatch.delivery_task, deliverydispatch.delivery_offer, deliverydispatch.delivery_assignment
    to amansi_app;
grant select on
    deliverydispatch.delivery_task, deliverydispatch.delivery_offer, deliverydispatch.delivery_assignment
    to amansi_admin;
