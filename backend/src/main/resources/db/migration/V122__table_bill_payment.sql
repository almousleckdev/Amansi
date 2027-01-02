alter table cartordering.table_visit add column cash_asked_at timestamptz;

create table cartordering.table_bill_payment (
    id uuid primary key,
    business_id uuid not null,
    visit_id uuid not null references cartordering.table_visit (id),
    customer_id uuid not null,
    amount_minor_units bigint not null check (amount_minor_units > 0),
    currency text not null,
    status text not null check (status in ('OPEN', 'PAID', 'CANCELLED')),
    started_at timestamptz not null,
    closed_at timestamptz,
    check ((status = 'OPEN') = (closed_at is null))
);

create unique index table_bill_payment_one_open_idx on cartordering.table_bill_payment (visit_id) where status = 'OPEN';
create index table_bill_payment_visit_idx on cartordering.table_bill_payment (visit_id);
create index table_bill_payment_open_since_idx on cartordering.table_bill_payment (started_at) where status = 'OPEN';

create table cartordering.table_bill_payment_order (
    bill_id uuid not null references cartordering.table_bill_payment (id),
    order_id uuid not null references cartordering.orders (id),
    business_id uuid not null,
    customer_id uuid not null,
    primary key (bill_id, order_id)
);

create index table_bill_payment_order_order_idx on cartordering.table_bill_payment_order (order_id);

alter table cartordering.table_bill_payment enable row level security;
alter table cartordering.table_bill_payment force row level security;
alter table cartordering.table_bill_payment_order enable row level security;
alter table cartordering.table_bill_payment_order force row level security;

create policy table_bill_payment_tenant_isolation on cartordering.table_bill_payment
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy table_bill_payment_customer_isolation on cartordering.table_bill_payment
    using (
        case
            when current_setting('app.customer_id', true) = '' then false
            else customer_id = current_setting('app.customer_id', true)::uuid
        end
    );

create policy table_bill_payment_order_tenant_isolation on cartordering.table_bill_payment_order
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy table_bill_payment_order_customer_isolation on cartordering.table_bill_payment_order
    using (
        case
            when current_setting('app.customer_id', true) = '' then false
            else customer_id = current_setting('app.customer_id', true)::uuid
        end
    );

grant select, insert on cartordering.table_bill_payment, cartordering.table_bill_payment_order to amansi_app;
grant update (status, closed_at) on cartordering.table_bill_payment to amansi_app;
grant select, update on cartordering.table_bill_payment to amansi_admin;
grant select on cartordering.table_bill_payment_order to amansi_admin;
