create table vendormanagement.business (
    id uuid primary key,
    legal_name text not null,
    display_name text not null,
    status text not null,
    vertical text not null,
    owner_staff_account_id uuid,
    created_at timestamptz not null,
    updated_at timestamptz not null
);

alter table vendormanagement.business enable row level security;
alter table vendormanagement.business force row level security;

create policy business_isolation on vendormanagement.business
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else id = current_setting('app.current_business_id', true)::uuid
        end
    );

create table vendormanagement.location (
    id uuid primary key,
    business_id uuid not null,
    name text not null,
    latitude double precision not null,
    longitude double precision not null,
    status text not null,
    delivery_radius_meters integer not null,
    created_at timestamptz not null
);

create index location_business_id_idx on vendormanagement.location (business_id);

alter table vendormanagement.location enable row level security;
alter table vendormanagement.location force row level security;

create policy location_isolation on vendormanagement.location
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create table vendormanagement.vendor_staff_account (
    id uuid primary key,
    business_id uuid not null,
    phone_number text not null,
    role text not null,
    location_scope_type text not null,
    location_scope_ids text,
    created_at timestamptz not null
);

create index vendor_staff_account_business_id_idx on vendormanagement.vendor_staff_account (business_id);

create unique index vendor_staff_account_one_owner_per_business_idx
    on vendormanagement.vendor_staff_account (business_id)
    where role = 'OWNER';

alter table vendormanagement.vendor_staff_account enable row level security;
alter table vendormanagement.vendor_staff_account force row level security;

create policy vendor_staff_account_isolation on vendormanagement.vendor_staff_account
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

grant select, insert, update, delete on
    vendormanagement.business, vendormanagement.location, vendormanagement.vendor_staff_account
    to amansi_app;

grant usage on schema vendormanagement to amansi_admin;
grant select, insert, update, delete on
    vendormanagement.business, vendormanagement.location, vendormanagement.vendor_staff_account
    to amansi_admin;
