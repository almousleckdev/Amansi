create table catalog.product (
    id uuid primary key,
    business_id uuid not null,
    category_id uuid not null,
    name text not null,
    description text,
    base_price_minor_units bigint not null,
    base_price_currency text not null,
    image_url text,
    status text not null,
    created_at timestamptz not null
);

create index product_business_id_idx on catalog.product (business_id);

alter table catalog.product enable row level security;
alter table catalog.product force row level security;

create policy product_isolation on catalog.product
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create table catalog.option_group (
    id uuid primary key,
    business_id uuid not null,
    product_id uuid not null references catalog.product (id),
    name text not null,
    required boolean not null,
    min_selections integer not null,
    max_selections integer not null,
    display_order integer not null
);

create index option_group_business_id_idx on catalog.option_group (business_id);
create index option_group_product_id_idx on catalog.option_group (product_id);

alter table catalog.option_group enable row level security;
alter table catalog.option_group force row level security;

create policy option_group_isolation on catalog.option_group
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create table catalog.option (
    id uuid primary key,
    business_id uuid not null,
    option_group_id uuid not null references catalog.option_group (id),
    name text not null,
    price_delta_minor_units bigint not null,
    price_delta_currency text not null,
    display_order integer not null
);

create index option_business_id_idx on catalog.option (business_id);
create index option_option_group_id_idx on catalog.option (option_group_id);

alter table catalog.option enable row level security;
alter table catalog.option force row level security;

create policy option_isolation on catalog.option
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create table catalog.menu_group (
    id uuid primary key,
    business_id uuid not null,
    name text not null,
    display_order integer not null,
    created_at timestamptz not null
);

create index menu_group_business_id_idx on catalog.menu_group (business_id);

alter table catalog.menu_group enable row level security;
alter table catalog.menu_group force row level security;

create policy menu_group_isolation on catalog.menu_group
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create table catalog.menu_group_product (
    id uuid primary key,
    business_id uuid not null,
    menu_group_id uuid not null references catalog.menu_group (id),
    product_id uuid not null,
    constraint menu_group_product_unique unique (menu_group_id, product_id)
);

create index menu_group_product_business_id_idx on catalog.menu_group_product (business_id);
create index menu_group_product_menu_group_id_idx on catalog.menu_group_product (menu_group_id);

alter table catalog.menu_group_product enable row level security;
alter table catalog.menu_group_product force row level security;

create policy menu_group_product_isolation on catalog.menu_group_product
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

grant select, insert, update, delete on
    catalog.product, catalog.option_group, catalog.option, catalog.menu_group, catalog.menu_group_product
    to amansi_app;

grant usage on schema catalog to amansi_admin;
grant select, insert, update, delete on
    catalog.product, catalog.option_group, catalog.option, catalog.menu_group, catalog.menu_group_product
    to amansi_admin;
