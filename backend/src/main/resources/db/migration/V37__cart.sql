create table cartordering.cart (
    id uuid primary key,
    customer_id uuid not null,
    business_id uuid not null,
    location_id uuid not null,
    status text not null,
    created_at timestamptz not null,
    updated_at timestamptz not null
);

create index cart_customer_id_idx on cartordering.cart (customer_id);
create index cart_business_id_idx on cartordering.cart (business_id);

create unique index cart_one_active_per_customer_idx
    on cartordering.cart (customer_id)
    where status = 'ACTIVE';

create table cartordering.cart_line (
    id uuid primary key,
    cart_id uuid not null references cartordering.cart (id),
    business_id uuid not null,
    product_id uuid not null,
    quantity integer not null,
    unit_price_minor_units bigint not null,
    unit_price_currency text not null,
    created_at timestamptz not null,
    updated_at timestamptz not null
);

create index cart_line_cart_id_idx on cartordering.cart_line (cart_id);
create index cart_line_business_id_idx on cartordering.cart_line (business_id);

create table cartordering.cart_line_option (
    id uuid primary key,
    cart_line_id uuid not null references cartordering.cart_line (id),
    business_id uuid not null,
    option_id uuid not null,
    constraint cart_line_option_unique unique (cart_line_id, option_id)
);

create index cart_line_option_business_id_idx on cartordering.cart_line_option (business_id);

alter table cartordering.cart enable row level security;
alter table cartordering.cart force row level security;
alter table cartordering.cart_line enable row level security;
alter table cartordering.cart_line force row level security;
alter table cartordering.cart_line_option enable row level security;
alter table cartordering.cart_line_option force row level security;

create policy cart_tenant_isolation on cartordering.cart
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy cart_customer_isolation on cartordering.cart
    using (
        case
            when current_setting('app.customer_id', true) = '' then false
            else customer_id = current_setting('app.customer_id', true)::uuid
        end
    );

create policy cart_line_tenant_isolation on cartordering.cart_line
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy cart_line_customer_isolation on cartordering.cart_line
    using (
        exists (
            select 1 from cartordering.cart c
            where c.id = cart_line.cart_id and c.business_id = cart_line.business_id)
    );

create policy cart_line_option_tenant_isolation on cartordering.cart_line_option
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy cart_line_option_customer_isolation on cartordering.cart_line_option
    using (
        exists (
            select 1 from cartordering.cart_line l
            where l.id = cart_line_option.cart_line_id and l.business_id = cart_line_option.business_id)
    );

grant select, insert, update, delete on
    cartordering.cart, cartordering.cart_line, cartordering.cart_line_option
    to amansi_app;
