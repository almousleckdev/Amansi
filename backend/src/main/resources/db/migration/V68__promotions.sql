create table promotions.campaign (
    id uuid primary key,
    owner text not null check (owner in ('PLATFORM', 'VENDOR')),
    business_id uuid,
    name text not null check (char_length(name) between 1 and 120),
    objective text check (objective is null or char_length(objective) <= 500),
    budget_minor_units bigint check (budget_minor_units is null or budget_minor_units > 0),
    valid_from timestamptz not null,
    valid_until timestamptz not null,
    status text not null check (status in ('ACTIVE', 'PAUSED', 'ENDED')),
    created_by uuid not null,
    created_at timestamptz not null,
    updated_at timestamptz not null,
    check (valid_until > valid_from),
    check (owner = 'PLATFORM' or business_id is not null),
    check (owner = 'VENDOR' or business_id is null)
);

create index campaign_owner_idx on promotions.campaign (owner, business_id, status);

create table promotions.promotion (
    id uuid primary key,
    owner text not null check (owner in ('PLATFORM', 'VENDOR')),
    business_id uuid,
    campaign_id uuid references promotions.campaign (id),
    name text not null check (char_length(name) between 1 and 120),
    description text check (description is null or char_length(description) <= 500),
    scope text not null check (scope in ('PLATFORM_WIDE', 'BUSINESS', 'LOCATIONS')),
    audience text not null check (audience in ('EVERYONE', 'NEW_CUSTOMERS')),
    target text not null check (target in ('FOOD', 'DELIVERY_FEE', 'SERVICE_FEE')),
    kind text not null check (kind in ('PERCENTAGE', 'FIXED')),
    value bigint not null check (value > 0),
    max_discount_minor_units bigint check (max_discount_minor_units is null or max_discount_minor_units > 0),
    minimum_order_minor_units bigint check (minimum_order_minor_units is null or minimum_order_minor_units > 0),
    funding text not null check (funding in ('PLATFORM', 'VENDOR', 'SPLIT')),
    platform_share_basis_points integer,
    per_customer_limit integer check (per_customer_limit is null or per_customer_limit > 0),
    total_usage_limit integer check (total_usage_limit is null or total_usage_limit > 0),
    total_budget_minor_units bigint check (total_budget_minor_units is null or total_budget_minor_units > 0),
    valid_from timestamptz not null,
    valid_until timestamptz not null,
    priority integer not null default 0,
    status text not null check (status in ('DRAFT', 'PENDING_APPROVAL', 'ACTIVE', 'PAUSED', 'ENDED', 'REJECTED')),
    created_by uuid not null,
    approved_by uuid,
    approved_at timestamptz,
    rejection_reason text,
    created_at timestamptz not null,
    updated_at timestamptz not null,
    check (valid_until > valid_from),
    check (owner = 'PLATFORM' or business_id is not null),
    check (owner = 'VENDOR' or business_id is null),
    check (owner <> 'VENDOR' or funding = 'VENDOR'),
    check (funding <> 'SPLIT' or platform_share_basis_points between 1 and 9999),
    check (funding = 'SPLIT' or platform_share_basis_points is null),
    check (target = 'FOOD' or owner = 'PLATFORM'),
    check (kind <> 'PERCENTAGE' or value between 1 and 10000),
    check ((scope = 'PLATFORM_WIDE') = (business_id is null))
);

create index promotion_status_idx on promotions.promotion (status, valid_from, valid_until);
create index promotion_business_idx on promotions.promotion (business_id);
create index promotion_campaign_idx on promotions.promotion (campaign_id);

create table promotions.promotion_location (
    promotion_id uuid not null references promotions.promotion (id) on delete cascade,
    location_id uuid not null,
    primary key (promotion_id, location_id)
);

create table promotions.coupon (
    id uuid primary key,
    code text not null,
    source text not null check (source in ('MANUAL', 'CAMPAIGN')),
    owner text not null check (owner in ('PLATFORM', 'VENDOR')),
    business_id uuid,
    campaign_id uuid references promotions.campaign (id),
    description text check (description is null or char_length(description) <= 500),
    target text not null check (target in ('FOOD', 'DELIVERY_FEE', 'SERVICE_FEE')),
    kind text not null check (kind in ('PERCENTAGE', 'FIXED')),
    value bigint not null check (value > 0),
    max_discount_minor_units bigint check (max_discount_minor_units is null or max_discount_minor_units > 0),
    minimum_order_minor_units bigint check (minimum_order_minor_units is null or minimum_order_minor_units > 0),
    funding text not null check (funding in ('PLATFORM', 'VENDOR', 'SPLIT')),
    platform_share_basis_points integer,
    valid_from timestamptz not null,
    valid_until timestamptz not null,
    usage_limit_total integer check (usage_limit_total is null or usage_limit_total > 0),
    usage_limit_per_customer integer check (usage_limit_per_customer is null or usage_limit_per_customer > 0),
    status text not null check (status in ('DRAFT', 'PENDING_APPROVAL', 'ACTIVE', 'PAUSED', 'ENDED', 'REJECTED')),
    created_by uuid not null,
    approved_by uuid,
    approved_at timestamptz,
    rejection_reason text,
    created_at timestamptz not null,
    updated_at timestamptz not null,
    check (valid_until > valid_from),
    check (owner = 'PLATFORM' or business_id is not null),
    check (owner = 'VENDOR' or business_id is null),
    check (owner <> 'VENDOR' or funding = 'VENDOR'),
    check (funding <> 'SPLIT' or platform_share_basis_points between 1 and 9999),
    check (funding = 'SPLIT' or platform_share_basis_points is null),
    check (target = 'FOOD' or owner = 'PLATFORM'),
    check (kind <> 'PERCENTAGE' or value between 1 and 10000),
    check (code = upper(code) and code ~ '^[A-Z0-9]{4,20}$')
);

create unique index coupon_code_idx on promotions.coupon (code);
create index coupon_status_idx on promotions.coupon (status, valid_from, valid_until);
create index coupon_business_idx on promotions.coupon (business_id);
create index coupon_campaign_idx on promotions.coupon (campaign_id);

create table promotions.promotion_application (
    id uuid primary key,
    promotion_id uuid not null references promotions.promotion (id),
    customer_id uuid not null,
    order_id uuid not null,
    status text not null check (status in ('RESERVED', 'CONSUMED', 'RELEASED')),
    amount_minor_units bigint not null check (amount_minor_units >= 0),
    reserved_at timestamptz not null,
    consumed_at timestamptz,
    released_at timestamptz,
    unique (order_id, promotion_id)
);

create index promotion_application_promotion_idx on promotions.promotion_application (promotion_id, status);
create index promotion_application_customer_idx on promotions.promotion_application (promotion_id, customer_id, status);

create table promotions.coupon_redemption (
    id uuid primary key,
    coupon_id uuid not null references promotions.coupon (id),
    customer_id uuid not null,
    order_id uuid not null,
    status text not null check (status in ('RESERVED', 'CONSUMED', 'RELEASED')),
    amount_minor_units bigint not null check (amount_minor_units >= 0),
    reserved_at timestamptz not null,
    consumed_at timestamptz,
    released_at timestamptz,
    unique (order_id, coupon_id)
);

create index coupon_redemption_coupon_idx on promotions.coupon_redemption (coupon_id, status);
create index coupon_redemption_customer_idx on promotions.coupon_redemption (coupon_id, customer_id, status);

create table cartordering.order_discount (
    id uuid primary key,
    order_id uuid not null references cartordering.orders (id),
    business_id uuid not null,
    source_type text not null check (source_type in ('PROMOTION', 'COUPON')),
    source_id uuid not null,
    source_label text not null,
    target text not null check (target in ('FOOD', 'DELIVERY_FEE', 'SERVICE_FEE')),
    amount_minor_units bigint not null check (amount_minor_units > 0),
    platform_funded_minor_units bigint not null check (platform_funded_minor_units >= 0),
    vendor_funded_minor_units bigint not null check (vendor_funded_minor_units >= 0),
    check (amount_minor_units = platform_funded_minor_units + vendor_funded_minor_units)
);

create index order_discount_order_idx on cartordering.order_discount (order_id);
create index order_discount_business_idx on cartordering.order_discount (business_id);

alter table cartordering.orders
    add column discount_minor_units bigint not null default 0 check (discount_minor_units >= 0),
    add column platform_funded_discount_minor_units bigint not null default 0 check (platform_funded_discount_minor_units >= 0),
    add column vendor_funded_discount_minor_units bigint not null default 0 check (vendor_funded_discount_minor_units >= 0),
    add constraint orders_discount_split check (discount_minor_units = platform_funded_discount_minor_units + vendor_funded_discount_minor_units);

alter table promotions.campaign enable row level security;
alter table promotions.campaign force row level security;
alter table promotions.promotion enable row level security;
alter table promotions.promotion force row level security;
alter table promotions.coupon enable row level security;
alter table promotions.coupon force row level security;
alter table cartordering.order_discount enable row level security;
alter table cartordering.order_discount force row level security;

create policy campaign_tenant_isolation on promotions.campaign
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy promotion_tenant_isolation on promotions.promotion
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy coupon_tenant_isolation on promotions.coupon
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy order_discount_tenant_isolation on cartordering.order_discount
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy order_discount_customer_isolation on cartordering.order_discount
    using (
        exists (
            select 1 from cartordering.orders o
            where o.id = order_discount.order_id and o.business_id = order_discount.business_id)
    );

grant select, insert, update on promotions.campaign, promotions.promotion, promotions.coupon to amansi_app;
grant select, insert, delete on promotions.promotion_location to amansi_app;
grant select, insert, update on promotions.promotion_application, promotions.coupon_redemption to amansi_app;
grant select, insert on cartordering.order_discount to amansi_app;
grant usage on schema promotions to amansi_admin;
grant select, insert, update on promotions.campaign, promotions.promotion, promotions.coupon to amansi_admin;
grant select, insert, delete on promotions.promotion_location to amansi_admin;
grant select, insert, update on promotions.promotion_application, promotions.coupon_redemption to amansi_admin;
grant select, insert on cartordering.order_discount to amansi_admin;
