create table cartordering.orders (
    id uuid primary key,
    customer_id uuid not null,
    business_id uuid not null,
    location_id uuid not null,
    business_display_name text not null,
    location_name text not null,
    reference text not null,
    status text not null,
    delivery_latitude double precision not null,
    delivery_longitude double precision not null,
    delivery_landmark text not null,
    delivery_label text,
    delivery_note text,
    distance_meters bigint not null,
    subtotal_minor_units bigint not null,
    delivery_fee_minor_units bigint not null,
    commission_minor_units bigint not null,
    commission_rate_basis_points integer not null,
    total_minor_units bigint not null,
    currency text not null,
    placed_at timestamptz not null,
    cancelled_at timestamptz,
    updated_at timestamptz not null
);

create unique index orders_reference_idx on cartordering.orders (reference);
create index orders_customer_placed_idx on cartordering.orders (customer_id, placed_at desc);
create index orders_business_id_idx on cartordering.orders (business_id);

create table cartordering.order_line (
    id uuid primary key,
    order_id uuid not null references cartordering.orders (id),
    business_id uuid not null,
    product_id uuid not null,
    product_name text not null,
    unit_price_minor_units bigint not null,
    quantity integer not null,
    line_total_minor_units bigint not null,
    position integer not null
);

create index order_line_order_id_idx on cartordering.order_line (order_id);
create index order_line_business_id_idx on cartordering.order_line (business_id);

create table cartordering.order_line_option (
    id uuid primary key,
    order_line_id uuid not null references cartordering.order_line (id),
    business_id uuid not null,
    option_id uuid not null,
    option_name text not null,
    price_delta_minor_units bigint not null
);

create index order_line_option_line_id_idx on cartordering.order_line_option (order_line_id);
create index order_line_option_business_id_idx on cartordering.order_line_option (business_id);

alter table cartordering.orders enable row level security;
alter table cartordering.orders force row level security;
alter table cartordering.order_line enable row level security;
alter table cartordering.order_line force row level security;
alter table cartordering.order_line_option enable row level security;
alter table cartordering.order_line_option force row level security;

create policy orders_tenant_isolation on cartordering.orders
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy orders_customer_isolation on cartordering.orders
    using (
        case
            when current_setting('app.customer_id', true) = '' then false
            else customer_id = current_setting('app.customer_id', true)::uuid
        end
    );

create policy order_line_tenant_isolation on cartordering.order_line
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy order_line_customer_isolation on cartordering.order_line
    using (
        exists (
            select 1 from cartordering.orders o
            where o.id = order_line.order_id and o.business_id = order_line.business_id)
    );

create policy order_line_option_tenant_isolation on cartordering.order_line_option
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy order_line_option_customer_isolation on cartordering.order_line_option
    using (
        exists (
            select 1 from cartordering.order_line l
            where l.id = order_line_option.order_line_id and l.business_id = order_line_option.business_id)
    );

grant select, insert, update, delete on
    cartordering.orders, cartordering.order_line, cartordering.order_line_option
    to amansi_app;
