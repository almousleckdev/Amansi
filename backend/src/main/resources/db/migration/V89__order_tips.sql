create table paymentscommission.tip (
    id uuid primary key,
    order_id uuid not null,
    order_reference text not null,
    customer_id uuid not null,
    driver_id uuid not null,
    business_id uuid not null,
    business_name text not null,
    amount_minor_units bigint not null check (amount_minor_units > 0),
    currency text not null,
    status text not null check (status in ('PENDING', 'CAPTURED', 'FAILED')),
    provider text not null,
    provider_reference text not null,
    captured_at timestamptz,
    created_at timestamptz not null,
    updated_at timestamptz not null,
    check ((status = 'CAPTURED') = (captured_at is not null))
);

create unique index tip_provider_reference_idx on paymentscommission.tip (provider_reference);
create unique index tip_one_captured_per_order_idx on paymentscommission.tip (order_id) where status = 'CAPTURED';
create unique index tip_one_pending_per_order_idx on paymentscommission.tip (order_id) where status = 'PENDING';
create index tip_customer_created_idx on paymentscommission.tip (customer_id, created_at desc);
create index tip_driver_captured_idx on paymentscommission.tip (driver_id, captured_at desc) where status = 'CAPTURED';
create index tip_pending_created_idx on paymentscommission.tip (created_at) where status = 'PENDING';

grant select, insert on paymentscommission.tip to amansi_app;
grant select, insert, update on paymentscommission.tip to amansi_admin;
