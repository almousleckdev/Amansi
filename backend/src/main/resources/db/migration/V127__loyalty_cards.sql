create schema if not exists loyalty authorization amansi_app;
grant usage on schema loyalty to amansi_app, amansi_admin;

create table loyalty.programme (
    business_id uuid primary key,
    active boolean not null,
    visits_needed integer not null check (visits_needed between 5 and 20),
    minimum_minor_units bigint not null check (minimum_minor_units >= 0),
    currency text not null,
    product_id uuid not null,
    product_name text not null,
    stopped_at timestamptz,
    updated_by uuid not null,
    updated_at timestamptz not null,
    constraint programme_stopped_when_inactive check (active = (stopped_at is null))
);

create table loyalty.card (
    id uuid primary key,
    business_id uuid not null,
    customer_id uuid not null,
    location_id uuid not null,
    business_display_name text not null,
    visits_needed integer not null check (visits_needed between 5 and 20),
    product_id uuid not null,
    product_name text not null,
    started_at timestamptz not null,
    completed_at timestamptz
);

create unique index card_one_open_idx on loyalty.card (customer_id, business_id) where completed_at is null;
create index card_business_idx on loyalty.card (business_id, completed_at);

create table loyalty.stamp (
    id uuid primary key,
    card_id uuid not null references loyalty.card (id) on delete cascade,
    business_id uuid not null,
    customer_id uuid not null,
    source_kind text not null check (source_kind in ('DELIVERY', 'TABLE')),
    source_id uuid not null,
    visit_day date not null,
    paid_minor_units bigint not null check (paid_minor_units >= 0),
    stamped_at timestamptz not null,
    taken_back_at timestamptz
);

create unique index stamp_once_per_visit_idx on loyalty.stamp (source_id, customer_id);
create unique index stamp_once_a_day_idx on loyalty.stamp (customer_id, business_id, visit_day) where taken_back_at is null;
create index stamp_card_idx on loyalty.stamp (card_id);
create index stamp_business_idx on loyalty.stamp (business_id);

create table loyalty.gift (
    id uuid primary key,
    card_id uuid not null unique references loyalty.card (id) on delete cascade,
    business_id uuid not null,
    customer_id uuid not null,
    location_id uuid not null,
    business_display_name text not null,
    product_id uuid not null,
    product_name text not null,
    won_at timestamptz not null,
    expires_at timestamptz not null,
    reminded_at timestamptz,
    used_at timestamptz,
    order_id uuid,
    visit_id uuid,
    given_by uuid,
    constraint gift_used_in_one_place check (
        (used_at is null and order_id is null and visit_id is null and given_by is null)
        or (used_at is not null and order_id is not null and visit_id is null and given_by is null)
        or (used_at is not null and order_id is null and visit_id is not null and given_by is not null))
);

create unique index gift_one_per_order_idx on loyalty.gift (order_id) where order_id is not null;
create index gift_customer_idx on loyalty.gift (customer_id, business_id);
create index gift_business_idx on loyalty.gift (business_id);
create index gift_to_remind_idx on loyalty.gift (expires_at) where used_at is null and reminded_at is null;

alter table loyalty.programme enable row level security;
alter table loyalty.programme force row level security;
alter table loyalty.card enable row level security;
alter table loyalty.card force row level security;
alter table loyalty.stamp enable row level security;
alter table loyalty.stamp force row level security;
alter table loyalty.gift enable row level security;
alter table loyalty.gift force row level security;

create policy card_tenant_isolation on loyalty.card
    using (business_id = nullif(current_setting('app.current_business_id', true), '')::uuid);
create policy card_customer_read on loyalty.card
    for select
    using (customer_id = nullif(current_setting('app.customer_id', true), '')::uuid);

create policy programme_tenant_isolation on loyalty.programme
    using (business_id = nullif(current_setting('app.current_business_id', true), '')::uuid);
create policy programme_customer_read on loyalty.programme
    for select
    using (
        exists (
            select 1 from loyalty.card c
            where c.business_id = programme.business_id
                and c.customer_id = nullif(current_setting('app.customer_id', true), '')::uuid)
    );

create policy stamp_tenant_isolation on loyalty.stamp
    using (business_id = nullif(current_setting('app.current_business_id', true), '')::uuid);
create policy stamp_customer_read on loyalty.stamp
    for select
    using (customer_id = nullif(current_setting('app.customer_id', true), '')::uuid);

create policy gift_tenant_isolation on loyalty.gift
    using (business_id = nullif(current_setting('app.current_business_id', true), '')::uuid);
create policy gift_customer_isolation on loyalty.gift
    using (customer_id = nullif(current_setting('app.customer_id', true), '')::uuid);

grant select, insert, update on loyalty.programme to amansi_app;
grant select, update on loyalty.card, loyalty.gift to amansi_app;
grant select on loyalty.stamp to amansi_app;
grant select, insert, update, delete on loyalty.programme, loyalty.card, loyalty.stamp, loyalty.gift to amansi_admin;

alter table cartordering.order_discount
    drop constraint order_discount_source_type_check,
    add constraint order_discount_source_type_check check (source_type in ('PROMOTION', 'COUPON', 'LOYALTY'));
