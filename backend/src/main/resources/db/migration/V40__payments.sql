create table paymentscommission.payment (
    id uuid primary key,
    order_id uuid not null,
    customer_id uuid not null,
    business_id uuid not null,
    amount_minor_units bigint not null,
    currency text not null,
    status text not null,
    provider text not null,
    provider_reference text not null,
    refund_reference text,
    captured_at timestamptz,
    refunded_at timestamptz,
    created_at timestamptz not null,
    updated_at timestamptz not null
);

create unique index payment_order_id_idx on paymentscommission.payment (order_id);
create unique index payment_provider_reference_idx on paymentscommission.payment (provider_reference);
create index payment_customer_id_idx on paymentscommission.payment (customer_id);
create index payment_business_id_idx on paymentscommission.payment (business_id);
create index payment_status_idx on paymentscommission.payment (status);

create table paymentscommission.payment_webhook_event (
    provider_event_id text primary key,
    payment_id uuid,
    event_type text not null,
    outcome text,
    received_at timestamptz not null
);

alter table paymentscommission.payment enable row level security;
alter table paymentscommission.payment force row level security;

create policy payment_tenant_isolation on paymentscommission.payment
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy payment_customer_isolation on paymentscommission.payment
    using (
        case
            when current_setting('app.customer_id', true) = '' then false
            else customer_id = current_setting('app.customer_id', true)::uuid
        end
    );

grant usage on schema paymentscommission to amansi_admin;
grant select, insert on paymentscommission.payment to amansi_app;
grant select, insert, update on paymentscommission.payment to amansi_admin;
grant select, insert, update on paymentscommission.payment_webhook_event to amansi_admin;
